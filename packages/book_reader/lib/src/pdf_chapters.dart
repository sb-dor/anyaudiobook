import 'package:book_reader/src/pdf_book.dart';
import 'package:book_reader/src/pdf_paragraphs.dart';
import 'package:book_reader/src/raw_book.dart';

/// A part of the outline with more text than this is read by the chapters listed under it, as
/// in EPUB.
const int _longPart = 80000;

/// The entries of [outline] that make chapters, in page order: its top level, past a single line
/// that wraps the book, a very long part by its chapters, those without a page of the book left
/// out.
List<PdfOutlineEntry> chapterEntries(List<PdfOutlineEntry> outline, List<PdfPageLines> pages) {
  var top = outline;
  while (top.length == 1 && top.single.entries.isNotEmpty) {
    top = top.single.entries;
  }
  bool exists(PdfOutlineEntry entry) => entry.page >= 0 && entry.page < pages.length;

  final result = <PdfOutlineEntry>[];
  void add(List<PdfOutlineEntry> level, int end) {
    final sorted = _byPage(level.where(exists));
    for (final (index, entry) in sorted.indexed) {
      final next = index + 1 < sorted.length ? sorted[index + 1].page : end;
      result.add(entry);
      var length = 0;
      for (var page = entry.page; page < next && length <= _longPart; page++) {
        for (final line in pages[page].lines) {
          length += line.text.length;
        }
      }
      if (length > _longPart) add(entry.entries, next);
    }
  }

  add(top, pages.length);
  return _byPage(result);
}

/// [entries] by their pages, those of one page in the order given.
List<PdfOutlineEntry> _byPage(Iterable<PdfOutlineEntry> entries) {
  final numbered = entries.indexed.toList()
    ..sort((a, b) {
      final byPage = a.$2.page.compareTo(b.$2.page);
      return byPage != 0 ? byPage : a.$1.compareTo(b.$1);
    });
  return <PdfOutlineEntry>[for (final (_, entry) in numbered) entry];
}

/// The chapters: each starts at its heading, or else at the first paragraph of its page.
List<RawChapter> chapters(Paragraphs text, List<PdfOutlineEntry> entries) {
  final paragraphs = text.texts;
  final cuts = <(int, String)>[];
  for (final entry in entries) {
    var start = text.headings[(entry.page, wordsOf(entry.title))];
    if (start == null) {
      final first = text.pages.indexWhere((page) => page >= entry.page);
      start = first < 0 ? paragraphs.length : first;
    }
    cuts.add((start, entry.title));
  }
  final ordered = cuts.indexed.toList()
    ..sort((a, b) {
      final byStart = a.$2.$1.compareTo(b.$2.$1);
      return byStart != 0 ? byStart : a.$1.compareTo(b.$1);
    });

  // Of chapters with no text between them, the first names it.
  final distinct = <(int, String)>[];
  for (final (_, cut) in ordered) {
    if (cut.$1 < paragraphs.length && distinct.lastOrNull?.$1 != cut.$1) distinct.add(cut);
  }

  RawChapter chapter(String? title, int start, int end) {
    // Short lines without a full stop at the start may be the heading that says the title.
    var headings = 0;
    while (title != null &&
        headings < 3 &&
        start + headings < end &&
        paragraphs[start + headings].length <= 200 &&
        !sentenceEnd.hasMatch(paragraphs[start + headings])) {
      headings++;
    }
    return RawChapter(title: title, paragraphs: paragraphs.sublist(start, end), headings: headings);
  }

  return <RawChapter>[
    if (distinct.isEmpty)
      chapter(null, 0, paragraphs.length)
    else ...<RawChapter>[
      if (distinct.first.$1 > 0) chapter(null, 0, distinct.first.$1),
      for (final (index, (start, title)) in distinct.indexed)
        chapter(
          title,
          start,
          index + 1 < distinct.length ? distinct[index + 1].$1 : paragraphs.length,
        ),
    ],
  ];
}
