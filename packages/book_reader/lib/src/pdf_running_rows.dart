import 'package:book_reader/src/pdf_book.dart';

/// The longest line that can be a running header or footer.
const int _runningLength = 100;

/// Running lines stand in this part of the page height at the top and at the bottom.
const double _edge = 0.2;

final RegExp _spaces = RegExp(r'\s+');

final RegExp _number = RegExp(r'\d+');

final RegExp _romanLine = RegExp(r'^[\W_]*([ivxl]+)[\W_]*$', unicode: true);

/// Removes from [rows] the headers, footers and page numbers: the rows at the top or bottom of a
/// page that most pages, or a few pages in a row, have too. Two rows deep at each edge.
void dropRunningRows(List<PdfPageLines> pages, List<List<List<PdfLine>>> rows) {
  /// What the row [depth] rows from an edge of page [index] can be known by; empty when it is not
  /// at that edge.
  List<String> keys(int index, {required bool top, required int depth}) {
    final page = rows[index];
    if (depth >= page.length) return const <String>[];
    final row = page[top ? depth : page.length - 1 - depth];
    final height = pages[index].height;
    final middle = row.first.middle;
    if (top ? middle > height * _edge : middle < height * (1 - _edge)) return const <String>[];
    return <String>[for (final key in _runningKeys(row, index)) '$top $key'];
  }

  final seen = <String, Set<int>>{};
  var textPages = 0;
  for (var index = 0; index < pages.length; index++) {
    if (rows[index].isEmpty) continue;
    textPages++;
    for (final top in const <bool>[true, false]) {
      for (var depth = 0; depth < 2; depth++) {
        for (final key in keys(index, top: top, depth: depth)) {
          (seen[key] ??= <int>{}).add(index);
        }
      }
    }
  }
  final running = <String>{
    for (final MapEntry(:key, :value) in seen.entries)
      if (value.length >= 2 && (value.length * 2 >= textPages || _inARow(value))) key,
  };

  // Decided for all pages before any row goes, as a row's depth changes with it.
  final dropped = <(int, List<PdfLine>)>[];
  for (var index = 0; index < pages.length; index++) {
    for (final top in const <bool>[true, false]) {
      for (var depth = 0; depth < 2; depth++) {
        if (!keys(index, top: top, depth: depth).any(running.contains)) break;
        dropped.add((index, rows[index][top ? depth : rows[index].length - 1 - depth]));
      }
    }
  }
  for (final (index, row) in dropped) {
    rows[index].remove(row);
  }
}

/// The text of [row] on page [page], and the same with each number told by how far it is from the
/// page, so that page numbers are alike and "Part 1", "Part 2" on every other page are not.
Iterable<String> _runningKeys(List<PdfLine> row, int page) sync* {
  final text = row.map((line) => line.text).join(' ').trim().replaceAll(_spaces, ' ').toLowerCase();
  if (text.length > _runningLength) return;
  yield text;
  for (final match in _number.allMatches(text)) {
    final number = int.tryParse(match[0]!);
    if (number != null) yield text.replaceRange(match.start, match.end, '#${number - page}');
  }
  final roman = _romanLine.firstMatch(text)?[1];
  if (roman != null) yield 'roman #${_romanValue(roman) - page}';
}

int _romanValue(String roman) {
  const values = <String, int>{'i': 1, 'v': 5, 'x': 10, 'l': 50};
  var total = 0;
  for (var i = 0; i < roman.length; i++) {
    final value = values[roman[i]]!;
    total += i + 1 < roman.length && values[roman[i + 1]]! > value ? -value : value;
  }
  return total;
}

/// Whether three of [pages], in order, are one or two apart: the pages of one side, or all.
bool _inARow(Set<int> pages) {
  var run = 1;
  int? last;
  for (final page in pages) {
    run = last != null && page - last <= 2 ? run + 1 : 1;
    if (run == 3) return true;
    last = page;
  }
  return false;
}
