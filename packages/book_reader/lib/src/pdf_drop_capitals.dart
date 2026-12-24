import 'package:book_reader/src/pdf_book.dart';
import 'package:book_reader/src/pdf_words.dart';

/// A line this many times higher than the text holds a drop capital, or is large type.
const double dropCapitalHeight = 1.8;

final RegExp _capitalAlone = RegExp(r'^[“"\x27«„(]?\p{Lu}$', unicode: true);
final RegExp _capitalFirst = RegExp(r'^([“"\x27«„(]?\p{Lu}) (\S.*)$', unicode: true);

/// The [lines] of a page, each drop capital made one with its word. [body] is the height of the
/// text. PDFium gives a drop capital with its first line as one tall line ("T HE sun"), or as a
/// piece beside it. A tall line is one when other lines stand beside it, further right.
List<PdfLine> withDropCapitals(List<PdfLine> lines, double body, PdfWords words) {
  final result = <PdfLine>[...lines];
  bool isTall(PdfLine line) => line.height > body * dropCapitalHeight;

  for (final capital in lines) {
    if (!isTall(capital) || !_capitalAlone.hasMatch(capital.text.trim())) continue;
    PdfLine? first;
    for (final line in result) {
      final beside =
          line.left >= capital.right - 2 &&
          line.left < capital.right + body * 3 &&
          line.top > capital.top - body &&
          line.top < capital.top + body;
      if (beside && (first == null || line.top < first.top)) first = line;
    }
    if (first == null) continue;
    final top = capital.top < first.top ? capital.top : first.top;
    result
      ..remove(first)
      ..[result.indexOf(capital)] = PdfLine(
        text: '${capital.text.trim()} ${first.text.trim()}',
        left: capital.left,
        top: top,
        width: first.right - capital.left,
        // As far down as the capital reaches: the lines beside it end there.
        height: capital.top + capital.height - top,
      );
  }

  for (final (index, line) in result.indexed) {
    if (!isTall(line)) continue;
    final match = _capitalFirst.firstMatch(line.text.trim());
    if (match == null) continue;
    final hasBeside = result.any(
      (other) =>
          other.left > line.left + body &&
          other.top > line.top + body / 2 &&
          other.top < line.top + line.height - body / 2,
    );
    if (!hasBeside) continue;
    result[index] = PdfLine(
      text: words.withCapital(match[1]!, match[2]!),
      left: line.left,
      top: line.top,
      width: line.width,
      height: line.height,
    );
  }
  return result;
}
