/// Pages of a typeset book for the tests of `pdfBook`, with the sizes PDFium reports: a line is as
/// high as its letters reach, 10 points for 11-point type with descenders, less without.
library;

import 'package:book_reader/book_reader.dart';

const double margin = 40;
const double fullWidth = 280;
const double pitch = 14;

PdfLine line(
  String text,
  double top, {
  double left = margin,
  double width = fullWidth,
  double height = 10,
  double? size,
}) => PdfLine(
  text: text,
  left: left,
  top: top,
  width: width,
  height: height,
  // A line without letters has the size that its digits say.
  size:
      size ??
      (text.contains(RegExp(r'\p{L}', unicode: true))
          ? 11
          : (text.contains(RegExp('[0-9]')) ? height / 0.672 : null)),
);

PdfPageLines pageOf(List<PdfLine> lines) => PdfPageLines(width: 360, height: 540, lines: lines);

/// A running head, in small capitals at the top of a page.
PdfLine head(String text, {double left = margin, double width = 100}) =>
    line(text, 28.9, left: left, width: width, height: 6.2, size: 9);

/// A page number at the foot of a page.
PdfLine folio(String text) => line(text, 504, left: 178, width: 6, height: 6.1);

/// A heading in large type, centred.
PdfLine heading(String text, {double top = 80}) =>
    line(text, top, left: 110, width: 140, height: 15, size: 20);

/// A full page of its own words, none like those of another page. [end] closes its last line.
List<PdfLine> prose(int page, {double top = 150, String end = ''}) => <PdfLine>[
  for (final (index, word) in const ['alpha', 'bravo', 'delta', 'gamma', 'omega'].indexed)
    line(
      'the $word of leaf ${String.fromCharCode(0x61 + page)} runs on${index == 4 ? end : ''}',
      top + index * pitch,
    ),
];

/// The paragraphs of the whole book made of [pages].
List<String> paragraphsOf(List<PdfPageLines> pages) => <String>[
  for (final chapter in pdfBook(pages, const [], fileName: 'book.pdf').chapters)
    for (final paragraph in chapter.paragraphs) paragraph.join(' '),
];

String textOfPages(List<PdfPageLines> pages) => paragraphsOf(pages).join('\n');
