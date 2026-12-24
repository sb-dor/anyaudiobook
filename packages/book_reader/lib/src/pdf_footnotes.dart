import 'package:book_reader/src/pdf_book.dart';
import 'package:book_reader/src/pdf_words.dart';

/// Text this much smaller than the body text, or more, is in smaller type. The box of a line of low
/// letters is as small, so the size alone tells nothing.
const double smallType = 0.85;

/// A footnote starts with its number or mark.
final RegExp _mark = RegExp(r'^(\d{1,3}|[*†‡§])[\s.)\]]*[\p{L}“"«(]', unicode: true);

/// Where the footnotes of [lines], a page or a column from the top, start; the length of [lines]
/// when it has none. They stand at the bottom in smaller type, after a gap, and start with a mark
/// or are set closer than the text.
int footnoteStart(
  List<PdfLine> lines, {
  required double body,
  required double pitch,
  required double pageHeight,
}) {
  var small = lines.length;
  while (small > 0 && lines[small - 1].height < body * smallType) {
    small--;
  }
  for (var i = small < 1 ? 1 : small; i < lines.length; i++) {
    final line = lines[i];
    if (line.top < pageHeight / 2 || line.top - lines[i - 1].top <= pitch * 1.3) continue;
    final close = i + 1 < lines.length && lines[i + 1].top - line.top < pitch * smallType;
    if (close || _mark.hasMatch(line.text.trim())) return i;
  }
  return lines.length;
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
