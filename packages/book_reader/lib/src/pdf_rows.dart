import 'package:book_reader/src/pdf_book.dart';

/// [lines] from the top, those side by side together from the left.
List<List<PdfLine>> rowsOf(List<PdfLine> lines) {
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
  );
}

double median(List<double> values) {
  if (values.isEmpty) return 0;
  values.sort();
  return values[values.length ~/ 2];
}
