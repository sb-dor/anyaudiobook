import 'package:book_reader/src/pdf_book.dart';
import 'package:book_reader/src/pdf_rows.dart';
import 'package:book_reader/src/pdf_words.dart';

/// Type under this share of that of the text is smaller: 9 points in 10.5 are.
const double smallType = 0.9;

final RegExp _letter = RegExp(r'\p{L}', unicode: true);

/// A footnote starts with its number or mark.
final RegExp _mark = RegExp(
  r'^(\[\d{1,3}\]|[¹²³⁰⁴-⁹]+|\d{1,3}|[*†‡§])[\s.)\]]*[\p{L}“"«(]',
  unicode: true,
);

/// A day and its month, as under a letter, start no footnote.
final RegExp _date = RegExp(
  r'^\d{1,2}\s+(?:january|february|march|april|may|june|july|august|september|october|november|'
  'december|января|февраля|марта|апреля|мая|июня|июля|августа|сентября|октября|ноября|декабря)'
  r'(?:,?\s*\d{4}|\.?$)',
  caseSensitive: false,
  unicode: true,
);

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
  // By the middle size of their characters, so that a long line counts for more than a short one;
  // lines without letters say nothing.
  bool? isSmall(Iterable<PdfLine> lines) {
    final sizes = <double>[
      for (final line in lines)
        if (line.size case final size? when _letter.hasMatch(line.text))
          ...List<double>.filled(line.text.length, size),
    ];
    return sizes.isEmpty ? null : median(sizes) < body * smallType;
  }

  // Up from the bottom, a gap at a time. The lines from one gap to the next are judged together:
  // the size of a line with few letters is not sure.
  var start = lines.length;
  var end = lines.length;
  final goesOn = isSmall(next.where((line) => _letter.hasMatch(line.text)).take(1)) ?? false;
  for (var i = lines.length - 1; i > 0 && lines[i].top >= pageHeight / 2; i--) {
    final line = lines[i];
    if (line.top - lines[i - 1].top <= pitch * 1.3) continue;
    final small = isSmall(lines.sublist(i, end));
    if (small == false) break;
    end = i;
    final text = line.text.trim();
    final close = i + 1 < lines.length && lines[i + 1].top - line.top < pitch * smallType;
    if ((_mark.hasMatch(text) && !_date.hasMatch(text)) || (small == true && close && !goesOn))
      start = i;
  }
  return start;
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
