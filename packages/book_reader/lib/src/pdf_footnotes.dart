import 'package:book_reader/src/pdf_book.dart';
import 'package:book_reader/src/pdf_words.dart';

/// Text this much smaller than the body text, or more, is in smaller type. The box of a line of low
/// letters is as small, so the size alone tells nothing.
const double smallType = 0.85;

/// With a number or mark at its start, type a little smaller than the text is that of a note:
/// 9 points in 10.5.
const double _markedType = 0.92;

/// A footnote starts with its number or mark.
final RegExp _mark = RegExp(r'^(\d{1,3}|[*†‡§])[\s.)\]]*[\p{L}“"«(]', unicode: true);

/// Where the footnotes of [lines], a page or a column from the top, start; the length of [lines]
/// when it has none. They stand at the bottom in smaller type, after a gap, and start with a mark
/// or are set closer than the text. Without a mark, small text that goes on in the same type on
/// the [next] page is a letter or the like, not a note.
int footnoteStart(
  List<PdfLine> lines, {
  required List<PdfLine> next,
  required double body,
  required double pitch,
  required double pageHeight,
}) {
  /// Where the run of lines under [height] at the bottom starts.
  int under(double height) {
    var from = lines.length;
    while (from > 1 && lines[from - 1].height < height) {
      from--;
    }
    return from;
  }

  final small = under(body * smallType);
  final goesOn = _isSmall(next, body: body, pitch: pitch);
  for (var i = under(body * _markedType); i < lines.length; i++) {
    final line = lines[i];
    if (line.top < pageHeight / 2 || line.top - lines[i - 1].top <= pitch * 1.3) continue;
    if (_mark.hasMatch(line.text.trim())) return i;
    final close = i + 1 < lines.length && lines[i + 1].top - line.top < pitch * smallType;
    if (i >= small && close && !goesOn) return i;
  }
  return lines.length;
}

/// Whether [lines], a page, open in small type: low boxes all, or lines set close together.
bool _isSmall(List<PdfLine> lines, {required double body, required double pitch}) {
  if (lines.isEmpty) return false;
  final opening = lines.take(3).toList();
  return opening.every((line) => line.height < body * smallType) ||
      (opening.length > 1 && opening[1].top - opening[0].top < pitch * smallType);
}

/// The footnotes that [lines] make, one for each mark.
List<String> footnotesOf(List<PdfLine> lines, PdfWords words) {
  final notes = <String>[];
  final note = <String>[];
  for (final line in lines) {
    final text = line.text.trim();
    if (note.isNotEmpty && _mark.hasMatch(text)) {
      notes.add(note.join());
      note.clear();
    }
    if (note.isEmpty) {
      note.add(text);
    } else {
      words.addLine(note, text);
    }
  }
  if (note.isNotEmpty) notes.add(note.join());
  return notes;
}
