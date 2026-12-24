import 'package:book_reader/src/book_problem.dart';
import 'package:book_reader/src/book_text.dart';
import 'package:book_reader/src/pdf_chapters.dart';
import 'package:book_reader/src/pdf_columns.dart';
import 'package:book_reader/src/pdf_drop_capitals.dart';
import 'package:book_reader/src/pdf_paragraphs.dart';
import 'package:book_reader/src/pdf_rows.dart';
import 'package:book_reader/src/pdf_running_rows.dart';
import 'package:book_reader/src/pdf_words.dart';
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
    this.size,
  });

  final String text;
  final double left;
  final double top;
  final double width;
  final double height;

  /// The size of the type, about that in points; null for a line without letters. The height is
  /// only that of the ink: "a man" is lower than "The boy" in the same type. So the size answers
  /// what is larger or smaller, and the box where the line stands.
  final double? size;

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

final RegExp _letter = RegExp(r'\p{L}', unicode: true);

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

  final entries = chapterEntries(outline, pages);
  final (blocks, words) = _readingOrder(pages);
  final text = Paragraphs.of(blocks, entries, words);
  return bookText(
    RawBook(title: title, author: author, chapters: chapters(text, entries)),
    fileName: fileName,
  );
}

/// The lines of one page that belong together: the whole page, or one column of it.
typedef Block = ({int page, double pageHeight, int column, List<PdfLine> lines});

/// The pages as blocks of lines, in the order they are read, the running lines left out.
(List<Block>, PdfWords) _readingOrder(List<PdfPageLines> pages) {
  final lines = <List<PdfLine>>[
    for (final page in pages)
      <PdfLine>[
        for (final line in page.lines)
          if (line.text.trim().isNotEmpty) line,
      ],
  ];
  final body = median(<double>[
    for (final page in lines)
      for (final line in page) line.height,
  ]);
  final words = PdfWords(lines);
  final rows = <List<List<PdfLine>>>[
    for (final page in lines) rowsOf(withDropCapitals(page, body, words)),
  ];
  dropRunningRows(pages, rows, body);
  final blocks = <Block>[
    for (final (index, page) in pages.indexed)
      for (final (column, lines) in columns(<PdfLine>[
        for (final row in rows[index]) ...row,
      ], page.width))
        (
          page: index,
          pageHeight: page.height,
          column: column,
          lines: withRaisedCapitals(
            <PdfLine>[for (final row in rowsOf(lines)) join(row)],
            body,
            words,
          ),
        ),
  ];
  return (blocks, words);
}
