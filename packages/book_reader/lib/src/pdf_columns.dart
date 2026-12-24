import 'package:book_reader/src/pdf_book.dart';
import 'package:book_reader/src/pdf_rows.dart';

/// The most lines of a page compared to find two columns; a page with more is not a printed one.
const int _maxLines = 600;

/// How far into the space between the columns a line of the right one may start.
const double _slack = 1;

/// [lines] of a page of [width] in the runs they are read in, each with its column: 0 for lines
/// across the page, 1 and 2 for the left and right of two columns.
///
/// The page has two columns when a place parts enough wide lines on its left from enough on its
/// right, side by side. Lines across that place divide the columns into bands, each read left
/// first.
List<(int, List<PdfLine>)> columns(List<PdfLine> lines, double width) {
  final single = <(int, List<PdfLine>)>[if (lines.isNotEmpty) (0, lines)];
  if (lines.length < 6 || lines.length > _maxLines) return single;

  double? gutter;
  var best = 0;
  for (final x in <double>{for (final line in lines) line.left}) {
    final left = <PdfLine>[
      for (final line in lines)
        if (line.right <= x) line,
    ];
    final right = <PdfLine>[
      for (final line in lines)
        if (line.left >= x - _slack) line,
    ];
    final smaller = left.length < right.length ? left.length : right.length;
    if (smaller < 3 || smaller <= best) continue;
    if ((left.length + right.length) * 2 < lines.length) continue;
    if (!_areWide(left, width) || !_areWide(right, width) || !_sideBySide(left, right)) continue;
    gutter = x;
    best = smaller;
  }
  if (gutter == null) return single;
  final rightFrom = gutter - _slack;

  final across = <PdfLine>[
    for (final line in lines)
      if (line.right > gutter && line.left < rightFrom) line,
  ]..sort((a, b) => a.top.compareTo(b.top));
  final sides = <PdfLine>[
    for (final line in lines)
      if (line.right <= gutter || line.left >= rightFrom) line,
  ]..sort((a, b) => a.top.compareTo(b.top));

  final runs = <(int, List<PdfLine>)>[];
  void add(int column, Iterable<PdfLine> more) {
    if (more.isEmpty) return;
    if (runs.lastOrNull?.$1 == column) {
      runs.last.$2.addAll(more);
    } else {
      runs.add((column, <PdfLine>[...more]));
    }
  }

  var from = 0;
  void band(double end) {
    var to = from;
    while (to < sides.length && sides[to].top < end) {
      to++;
    }
    final inBand = sides.sublist(from, to);
    add(1, inBand.where((line) => line.left < rightFrom));
    add(2, inBand.where((line) => line.left >= rightFrom));
    from = to;
  }

  for (final line in across) {
    band(line.top);
    add(0, <PdfLine>[line]);
  }
  band(double.infinity);
  return runs;
}

/// Whether the middle width of [lines] is that of text, not of numbers in a margin.
bool _areWide(List<PdfLine> lines, double pageWidth) =>
    median(<double>[for (final line in lines) line.width]) >= pageWidth * 0.15;

/// Whether several lines of [left] have a line of [right] at their height, as the lines of two
/// columns do; lines that only stand above or below one another do not.
bool _sideBySide(List<PdfLine> left, List<PdfLine> right) {
  var shared = 0;
  for (final line in left) {
    if (right.any((other) => (line.middle - other.middle).abs() < line.height / 2)) shared++;
  }
  return shared >= 3;
}
