import 'package:book_reader/src/pdf_book.dart';
import 'package:book_reader/src/pdf_words.dart';

/// A line this many times higher than the text holds a drop capital, or is large type.
const double dropCapitalHeight = 1.8;

final RegExp _capitalAlone = RegExp(r'^[“"\x27«„(]?\p{Lu}$', unicode: true);
final RegExp _capitalStart = RegExp(r'^[“"\x27«„(]?\p{Lu}', unicode: true);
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
        size: first.size,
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
      size: line.size,
    );
  }
  return result;
}

/// The [lines] of a page, or of one of its columns, with each line that a raised capital opens
/// taken down to the box of its type: its ink is far higher than its letters are, and the next
/// line does not stand beside it.
List<PdfLine> withRaisedCapitals(List<PdfLine> lines, double body, PdfWords words) {
  final result = <PdfLine>[...lines];
  for (var i = 0; i + 1 < lines.length; i++) {
    final line = lines[i];
    final next = lines[i + 1];
    final text = line.text.trim();
    final size = line.size;
    final bottom = line.top + line.height;
    final opens =
        size != null &&
        size <= body * 1.2 &&
        line.height > size * 1.4 &&
        next.top > bottom - body / 2 &&
        _capitalStart.hasMatch(text);
    if (!opens) continue;
    final match = _capitalFirst.firstMatch(text);
    result[i] = PdfLine(
      text: match == null ? text : words.withCapital(match[1]!, match[2]!),
      left: line.left,
      top: bottom - size * 0.9,
      width: line.width,
      height: size * 0.9,
      size: line.size,
    );
  }
  return result;
}
