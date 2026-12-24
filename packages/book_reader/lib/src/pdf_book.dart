import 'package:book_reader/src/book_problem.dart';
import 'package:book_reader/src/book_text.dart';
import 'package:book_reader/src/raw_book.dart';

/// One line of text on a PDF page, in page coordinates: points from the top left corner of the page
/// as it is shown, its rotation applied.
final class PdfLine {
  const PdfLine({
    required this.text,
    required this.left,
    required this.top,
    required this.width,
    required this.height,
  });

  final String text;
  final double left;
  final double top;
  final double width;
  final double height;

  double get right => left + width;
  double get middle => top + height / 2;
}

/// The lines of one page, in any order, and the size of the page.
final class PdfPageLines {
  const PdfPageLines({required this.width, required this.height, required this.lines});

  final double width;
  final double height;
  final List<PdfLine> lines;
}

/// A line of the outline of a PDF: what it is called, the page it points at, counted from 0, and
/// the lines listed under it.
final class PdfOutlineEntry {
  const PdfOutlineEntry({required this.title, required this.page, this.entries = const []});

  final String title;
  final int page;
  final List<PdfOutlineEntry> entries;
}

/// A scan has next to no text: fewer letters than this on a page, on average.
const int _lettersPerPage = 20;

/// A part of the outline with more text than this is read by the chapters listed under it, as
/// in EPUB.
const int _longPart = 80000;

/// The longest line that can be a running header or footer.
const int _runningLength = 100;

/// Running lines stand in this part of the page height at the top and at the bottom.
const double _edge = 0.2;

/// The most lines of a page compared to find two columns; a page with more is not a printed one.
const int _columnLines = 600;

final RegExp _letter = RegExp(r'\p{L}', unicode: true);
final RegExp _spaces = RegExp(r'\s+');
final RegExp _number = RegExp(r'\d+');
final RegExp _word = RegExp(r'[\p{L}\p{N}]+', unicode: true);
final RegExp _romanLine = RegExp(r'^[\W_]*([ivxl]+)[\W_]*$', unicode: true);
final RegExp _sentenceEnd = RegExp(r'''[.!?…:]["'»”’)\]]*$''');
final RegExp _hyphenEnd = RegExp(r'[\p{L}\p{N}][-\u2010\u2011]$', unicode: true);
final RegExp _upperOrDigit = RegExp(r'^[\p{Lu}\p{N}]', unicode: true);

/// What the PDF whose [pages] these are is read aloud as. A PDF has no paragraphs, only lines, so
/// they are rebuilt: running headers, footers and page numbers are dropped, columns are read one
/// after the other, and the lines are joined into paragraphs. Chapters are the top level of the
/// [outline].
///
/// Throws [BookProblemException] with [BookProblem.photosOfPages] when the pages hold next to no
/// letters, and with [BookProblem.noText] when nothing is left to read. It takes as long as the
/// book is large, so an app calls it in an isolate.
BookText pdfBook(
  List<PdfPageLines> pages,
  List<PdfOutlineEntry> outline, {
  required String fileName,
  String? title,
  String? author,
}) {
  var letters = 0;
  for (final page in pages) {
    for (final line in page.lines) {
      letters += _letter.allMatches(line.text).length;
    }
  }
  if (letters < _lettersPerPage * pages.length) {
    throw const BookProblemException(BookProblem.photosOfPages);
  }

  final entries = _chapterEntries(outline, pages);
  final text = _Paragraphs.of(_readingOrder(pages), entries);
  return bookText(
    RawBook(title: title, author: author, chapters: _chapters(text, entries)),
    fileName: fileName,
  );
}

/// The lines of one page that belong together: the whole page, or one column of it.
typedef _Block = ({int page, int column, List<PdfLine> lines});

/// The pages as blocks of lines, in the order they are read, the running lines left out.
List<_Block> _readingOrder(List<PdfPageLines> pages) {
  final rows = <List<List<PdfLine>>>[
    for (final page in pages)
      _rows(<PdfLine>[
        for (final line in page.lines)
          if (line.text.trim().isNotEmpty) line,
      ]),
  ];
  _dropRunningRows(pages, rows);
  return <_Block>[
    for (final (index, page) in pages.indexed)
      for (final (column, lines) in _columns(<PdfLine>[
        for (final row in rows[index]) ...row,
      ], page.width))
        (page: index, column: column, lines: <PdfLine>[for (final row in _rows(lines)) _join(row)]),
  ];
}

/// [lines] from the top, those side by side together from the left.
List<List<PdfLine>> _rows(List<PdfLine> lines) {
  final sorted = <PdfLine>[...lines]..sort((a, b) => a.middle.compareTo(b.middle));
  final rows = <List<PdfLine>>[];
  for (final line in sorted) {
    final first = rows.lastOrNull?.first;
    if (first != null &&
        (line.middle - first.middle).abs() <
            (line.height > first.height ? line.height : first.height) / 2) {
      rows.last.add(line);
    } else {
      rows.add(<PdfLine>[line]);
    }
  }
  for (final row in rows) {
    row.sort((a, b) => a.left.compareTo(b.left));
  }
  return rows;
}

/// The pieces of one row as one line.
PdfLine _join(List<PdfLine> row) {
  var top = row.first.top;
  var bottom = top + row.first.height;
  var right = row.first.right;
  for (final line in row) {
    if (line.top < top) top = line.top;
    if (line.top + line.height > bottom) bottom = line.top + line.height;
    if (line.right > right) right = line.right;
  }
  return PdfLine(
    text: row.map((line) => line.text.trim()).join(' '),
    left: row.first.left,
    top: top,
    width: right - row.first.left,
    height: bottom - top,
  );
}

/// Removes from [rows] the headers, footers and page numbers: the rows at the top or bottom of a
/// page that most pages, or a few pages in a row, have too. Two rows deep at each edge.
void _dropRunningRows(List<PdfPageLines> pages, List<List<List<PdfLine>>> rows) {
  /// What the row [depth] rows from an edge of page [index] can be known by; empty when it is not
  /// at that edge.
  List<String> keys(int index, {required bool top, required int depth}) {
    final page = rows[index];
    if (depth >= page.length) return const <String>[];
    final row = page[top ? depth : page.length - 1 - depth];
    final height = pages[index].height;
    final middle = row.first.middle;
    if (top ? middle > height * _edge : middle < height * (1 - _edge)) return const <String>[];
    return <String>[for (final key in _runningKeys(row, index)) '$top $key'];
  }

  final seen = <String, Set<int>>{};
  var textPages = 0;
  for (var index = 0; index < pages.length; index++) {
    if (rows[index].isEmpty) continue;
    textPages++;
    for (final top in const <bool>[true, false]) {
      for (var depth = 0; depth < 2; depth++) {
        for (final key in keys(index, top: top, depth: depth)) {
          (seen[key] ??= <int>{}).add(index);
        }
      }
    }
  }
  final running = <String>{
    for (final MapEntry(:key, :value) in seen.entries)
      if (value.length >= 2 && (value.length * 2 >= textPages || _inARow(value))) key,
  };

  // Decided for all pages before any row goes, as a row's depth changes with it.
  final dropped = <(int, List<PdfLine>)>[];
  for (var index = 0; index < pages.length; index++) {
    for (final top in const <bool>[true, false]) {
      for (var depth = 0; depth < 2; depth++) {
        if (!keys(index, top: top, depth: depth).any(running.contains)) break;
        dropped.add((index, rows[index][top ? depth : rows[index].length - 1 - depth]));
      }
    }
  }
  for (final (index, row) in dropped) {
    rows[index].remove(row);
  }
}

/// The text of [row] on page [page], and the same with each number told by how far it is from the
/// page, so that page numbers are alike and "Part 1", "Part 2" on every other page are not.
Iterable<String> _runningKeys(List<PdfLine> row, int page) sync* {
  final text = row.map((line) => line.text).join(' ').trim().replaceAll(_spaces, ' ').toLowerCase();
  if (text.length > _runningLength) return;
  yield text;
  for (final match in _number.allMatches(text)) {
    final number = int.tryParse(match[0]!);
    if (number != null) yield text.replaceRange(match.start, match.end, '#${number - page}');
  }
  final roman = _romanLine.firstMatch(text)?[1];
  if (roman != null) yield 'roman #${_romanValue(roman) - page}';
}

int _romanValue(String roman) {
  const values = <String, int>{'i': 1, 'v': 5, 'x': 10, 'l': 50};
  var total = 0;
  for (var i = 0; i < roman.length; i++) {
    final value = values[roman[i]]!;
    total += i + 1 < roman.length && values[roman[i + 1]]! > value ? -value : value;
  }
  return total;
}

/// Whether three of [pages], in order, are one or two apart: the pages of one side, or all.
bool _inARow(Set<int> pages) {
  var run = 1;
  int? last;
  for (final page in pages) {
    run = last != null && page - last <= 2 ? run + 1 : 1;
    if (run == 3) return true;
    last = page;
  }
  return false;
}

/// [lines] of a page of [width] in the runs they are read in, each with its column: 0 for lines
/// across the page, 1 and 2 for the left and right of two columns.
///
/// The page has two columns when a place parts enough wide lines on its left from enough on its
/// right, side by side. Lines across that place divide the columns into bands, each read left
/// first.
List<(int, List<PdfLine>)> _columns(List<PdfLine> lines, double width) {
  final single = <(int, List<PdfLine>)>[if (lines.isNotEmpty) (0, lines)];
  if (lines.length < 6 || lines.length > _columnLines) return single;

  double? gutter;
  var best = 0;
  for (final x in <double>{for (final line in lines) line.left}) {
    final left = <PdfLine>[
      for (final line in lines)
        if (line.right <= x) line,
    ];
    final right = <PdfLine>[
      for (final line in lines)
        if (line.left >= x) line,
    ];
    final smaller = left.length < right.length ? left.length : right.length;
    if (smaller < 3 || smaller <= best) continue;
    if ((left.length + right.length) * 2 < lines.length) continue;
    if (!_areWide(left, width) || !_areWide(right, width) || !_sideBySide(left, right)) continue;
    gutter = x;
    best = smaller;
  }
  if (gutter == null) return single;

  final across = <PdfLine>[
    for (final line in lines)
      if (line.right > gutter && line.left < gutter) line,
  ]..sort((a, b) => a.top.compareTo(b.top));
  final sides = <PdfLine>[
    for (final line in lines)
      if (line.right <= gutter || line.left >= gutter) line,
  ]..sort((a, b) => a.top.compareTo(b.top));

  final runs = <(int, List<PdfLine>)>[];
  void add(int column, Iterable<PdfLine> more) {
    if (more.isEmpty) return;
    if (runs.lastOrNull?.$1 == column) {
      runs.last.$2.addAll(more);
    } else {
      runs.add((column, <PdfLine>[...more]));
    }
  }

  var from = 0;
  void band(double end) {
    var to = from;
    while (to < sides.length && sides[to].top < end) {
      to++;
    }
    final inBand = sides.sublist(from, to);
    add(1, inBand.where((line) => line.left < gutter!));
    add(2, inBand.where((line) => line.left >= gutter!));
    from = to;
  }

  for (final line in across) {
    band(line.top);
    add(0, <PdfLine>[line]);
  }
  band(double.infinity);
  return runs;
}

/// Whether the middle width of [lines] is that of text, not of numbers in a margin.
bool _areWide(List<PdfLine> lines, double pageWidth) =>
    _median(<double>[for (final line in lines) line.width]) >= pageWidth * 0.15;

bool _sideBySide(List<PdfLine> left, List<PdfLine> right) {
  double top(List<PdfLine> lines) => lines.map((line) => line.top).reduce((a, b) => a < b ? a : b);
  double bottom(List<PdfLine> lines) =>
      lines.map((line) => line.top + line.height).reduce((a, b) => a > b ? a : b);
  final shared =
      (bottom(left) < bottom(right) ? bottom(left) : bottom(right)) -
      (top(left) > top(right) ? top(left) : top(right));
  return shared > _median(<double>[for (final line in left) line.height]) * 2;
}

double _median(List<double> values) {
  if (values.isEmpty) return 0;
  values.sort();
  return values[values.length ~/ 2];
}

/// The words of [text] in lower case.
String _words(String text) => _word.allMatches(text.toLowerCase()).map((m) => m[0]).join(' ');

/// The paragraphs that the lines of the book make.
final class _Paragraphs {
  _Paragraphs._();

  /// Joins the lines of [blocks]. The headings of the chapters in [entries] stand alone.
  factory _Paragraphs.of(List<_Block> blocks, List<PdfOutlineEntry> entries) {
    final result = _Paragraphs._();
    final headings = <int, List<String>>{};
    for (final entry in entries) {
      (headings[entry.page] ??= <String>[]).add(_words(entry.title));
    }

    // The sizes of the text, to tell what differs from them.
    final pitches = <double>[];
    final heights = <double>[];
    final lefts = <(int, int), List<double>>{};
    final rights = <(int, int), List<double>>{};
    for (final (:page, :column, :lines) in blocks) {
      var left = lines.first.left;
      var right = lines.first.right;
      for (final (index, line) in lines.indexed) {
        heights.add(line.height);
        if (line.left < left) left = line.left;
        if (line.right > right) right = line.right;
        if (index > 0 && line.top > lines[index - 1].top) {
          pitches.add(line.top - lines[index - 1].top);
        }
      }
      (lefts[(page % 2, column)] ??= <double>[]).add(left);
      (rights[(page % 2, column)] ??= <double>[]).add(right);
    }
    final height = _median(heights);
    final pitch = pitches.length < 3 ? height * 1.2 : _median(pitches);
    // Left and right pages have margins of their own.
    final leftMargins = lefts.map((key, value) => MapEntry(key, _median(value)));
    final rightMargins = rights.map((key, value) => MapEntry(key, _median(value)));

    // The paragraph being joined, a piece for each line.
    final text = <String>[];
    String? previous;
    PdfLine? last;
    var lastPage = 0;
    var lastIsFull = false;
    var lastIsHeading = false;
    var startPage = 0;

    void end() {
      if (text.isEmpty) return;
      result.texts.add(text.join());
      result.pages.add(startPage);
      text.clear();
    }

    for (final (:page, :column, :lines) in blocks) {
      final margin = leftMargins[(page % 2, column)]!;
      final rightMargin = rightMargins[(page % 2, column)]!;
      for (final (index, line) in lines.indexed) {
        final current = line.text.trim();
        final words = _words(current);
        final isHeading = words.isNotEmpty && (headings[page]?.contains(words) ?? false);
        final before = previous;
        final lineBefore = last;
        var starts = before == null || lineBefore == null;
        if (!starts) {
          final endsSentence = _sentenceEnd.hasMatch(before);
          final indented =
              line.left - margin > height * 0.8 &&
              !(lastIsFull && (line.left - lineBefore.left).abs() < height / 2);
          final taller = line.height > height * 1.4 || lineBefore.height > height * 1.4;
          final newBlock = index == 0;
          starts =
              isHeading ||
              lastIsHeading ||
              indented ||
              (taller && (line.height - lineBefore.height).abs() > height * 0.2) ||
              (!newBlock && line.top - lineBefore.top > pitch * 1.5) ||
              (newBlock && endsSentence && !lastIsFull) ||
              (page != lastPage && endsSentence && headings.containsKey(page));
          // A word cut in two is not parted.
          if (before.endsWith('\u00AD') || (!isHeading && _hyphenEnd.hasMatch(before))) {
            starts = false;
          }
        }

        if (starts) {
          end();
          startPage = page;
          if (isHeading) result.headings[(page, words)] ??= result.texts.length;
          text.add(current);
        } else if (before!.endsWith('\u00AD')) {
          _glue(text, current, drop: 1);
        } else if (_hyphenEnd.hasMatch(before)) {
          _glue(text, current, drop: _upperOrDigit.hasMatch(current) ? 0 : 1);
        } else {
          text
            ..add(' ')
            ..add(current);
        }

        previous = current;
        last = line;
        lastPage = page;
        lastIsFull = line.right >= rightMargin - height * 2;
        lastIsHeading = isHeading;
      }
    }
    end();
    return result;
  }

  /// Adds [next] to [text] without a space, the [drop] last characters of it gone.
  static void _glue(List<String> text, String next, {required int drop}) {
    text
      ..last = text.last.substring(0, text.last.length - drop)
      ..add(next);
  }

  final List<String> texts = <String>[];

  /// The page each of [texts] starts on.
  final List<int> pages = <int>[];

  /// The paragraph that is the heading of a chapter, by its page and words.
  final Map<(int, String), int> headings = <(int, String), int>{};
}

/// The entries of [outline] that make chapters, in page order: its top level, past a single line
/// that wraps the book, a very long part by its chapters, those without a page of the book left
/// out.
List<PdfOutlineEntry> _chapterEntries(List<PdfOutlineEntry> outline, List<PdfPageLines> pages) {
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
List<RawChapter> _chapters(_Paragraphs text, List<PdfOutlineEntry> entries) {
  final paragraphs = text.texts;
  final cuts = <(int, String)>[];
  for (final entry in entries) {
    var start = text.headings[(entry.page, _words(entry.title))];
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
        !_sentenceEnd.hasMatch(paragraphs[start + headings])) {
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
