import 'package:book_reader/src/pdf_book.dart';
import 'package:book_reader/src/pdf_words.dart';

/// The share of the size of type that the ink of a line takes, from the tallest letters to the
/// lowest.
const double _inkShare = 0.9;

/// Ink over this share of the size of type is that of a raised capital: with an accent on a
/// capital and a low letter a line reaches 1.1.
const double _raisedInk = 1.2;

final RegExp _capitalAlone = RegExp(r'^[“"\x27«„(]?\p{Lu}$', unicode: true);
final RegExp _capitalStart = RegExp(r'^[“"\x27«„(]?\p{Lu}', unicode: true);
final RegExp _capitalFirst = RegExp(r'^([“"\x27«„(]?\p{Lu}) (\S.*)$', unicode: true);

/// Whether [other] stands beside the capital that opens [line]: under the first line, right of the
/// capital, and not below its foot. That tells a drop capital, however high it is: beside a raised
/// one or a line of large type there is no other line. [body] is the size of the type of the text.
bool standsBesideCapital(PdfLine other, PdfLine line, double body) =>
    other.left > line.left + 2 &&
    other.left < line.right &&
    other.top > line.top + body / 2 &&
    other.middle < line.top + line.height;

/// The [lines] of a page, each drop capital made one with its word. [body] is the size of the type
/// of the text. PDFium gives a drop capital with its first line as one tall line ("T HE sun"), or
/// as a piece beside it.
List<PdfLine> withDropCapitals(List<PdfLine> lines, double body, PdfWords words) {
  final result = <PdfLine>[...lines];
  bool isDropped(PdfLine line, {PdfLine? first}) =>
      result.any((other) => other != first && standsBesideCapital(other, line, body));

  for (final capital in lines) {
    if (!_capitalAlone.hasMatch(capital.text.trim())) continue;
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
    final joined = PdfLine(
      text: '${capital.text.trim()} ${first.text.trim()}',
      left: capital.left,
      top: top,
      width: first.right - capital.left,
      // As far down as the capital reaches: the lines beside it end there.
      height: capital.top + capital.height - top,
      size: first.size,
    );
    if (!isDropped(joined, first: first)) continue;
    result
      ..remove(first)
      ..[result.indexOf(capital)] = joined;
  }

  for (final (index, line) in result.indexed) {
    final match = _capitalFirst.firstMatch(line.text.trim());
    if (match == null || !isDropped(line)) continue;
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
/// taken down to the box of its type: its ink is higher than that of its other letters, and the
/// next line does not stand beside it.
List<PdfLine> withRaisedCapitals(List<PdfLine> lines, double body, PdfWords words) {
  final result = <PdfLine>[...lines];
  for (var i = 0; i + 1 < lines.length; i++) {
    final line = lines[i];
    final text = line.text.trim();
    final size = line.size;
    final opens =
        size != null &&
        size <= body * 1.2 &&
        line.height > size * _inkShare &&
        _capitalStart.hasMatch(text) &&
        !standsBesideCapital(lines[i + 1], line, body);
    if (!opens) continue;
    final match = line.height > size * _raisedInk ? _capitalFirst.firstMatch(text) : null;
    result[i] = PdfLine(
      text: match == null ? text : words.withCapital(match[1]!, match[2]!),
      left: line.left,
      top: line.top + line.height - size * _inkShare,
      width: line.width,
      height: size * _inkShare,
      size: line.size,
    );
  }
  return result;
}
