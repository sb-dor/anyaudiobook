import 'package:book_reader/src/pdf_book.dart';

/// The height under which a piece is a mark, a dash or a star, that fits any row it is in.
const double _markHeight = 5;

/// [lines] in rows from the top, the pieces side by side of each from the left. Pieces make a row
/// when they stand beside one another, not over one another, and are of a like height or stand on
/// one baseline.
List<List<PdfLine>> rowsOf(List<PdfLine> lines) {
  final sorted = <PdfLine>[...lines]..sort((a, b) => a.top.compareTo(b.top));
  final rows = <List<PdfLine>>[];
  for (final line in sorted) {
    // A mark stands lower than the letters of its row, so the next row may have started first.
    var found = false;
    for (var back = rows.length - 1; !found && back >= 0 && back >= rows.length - 2; back--) {
      if (_fits(line, rows[back])) {
        rows[back].add(line);
        found = true;
      }
    }
    if (!found) rows.add(<PdfLine>[line]);
  }
  for (final row in rows) {
    row.sort((a, b) => a.left.compareTo(b.left));
  }
  return rows;
}

bool _fits(PdfLine line, List<PdfLine> row) {
  var tallest = row.first;
  for (final piece in row) {
    if (line.left < piece.right - 1 && piece.left < line.right - 1) return false;
    if (piece.height > tallest.height) tallest = piece;
  }
  final (small, tall) = line.height < tallest.height ? (line, tallest) : (tallest, line);
  if (small.middle < tall.top - 1 || small.middle > tall.top + tall.height + 1) return false;
  final baselines = (small.top + small.height - tall.top - tall.height).abs();
  return small.height < _markHeight ||
      tall.height < small.height * 2 ||
      baselines <= tall.height * 0.15;
}

/// The pieces of one row as one line.
PdfLine join(List<PdfLine> row) {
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
    // That of most of the row: of the longest piece that has one.
    size: row
        .where((line) => line.size != null)
        .fold<PdfLine?>(
          null,
          (long, line) => (long?.text.length ?? 0) < line.text.length ? line : long,
        )
        ?.size,
  );
}

/// The size of the type of the text: that of the middle one of [lines]; their height where none
/// has a size.
double bodySize(Iterable<PdfLine> lines) {
  final sizes = <double>[for (final line in lines) ?line.size];
  return median(sizes.isEmpty ? <double>[for (final line in lines) line.height] : sizes);
}

double median(List<double> values) {
  if (values.isEmpty) return 0;
  values.sort();
  return values[values.length ~/ 2];
}
