import 'package:book_reader/src/pdf_book.dart';
import 'package:book_reader/src/pdf_rows.dart';

/// The longest line that can be a running header or footer.
const int _runningLength = 100;

/// The longest row taken for one that starts or ends with a page number.
const int _numberedLength = 60;

/// Running lines stand in this part of the page height at the top and at the bottom.
const double _edge = 0.2;

final RegExp _spaces = RegExp(r'\s+');
final RegExp _sentenceEnd = RegExp(r'''[.!?…]["'»”’)\]]*$''');
final RegExp _numberAlone = RegExp(
  r'^[^\p{L}\p{N}]*(\d{1,4}|[ivxl]+)[^\p{L}\p{N}]*$',
  unicode: true,
);
final RegExp _numberSetOff = RegExp(r'^(\d{1,4})\s*[|·•—–/]|[|·•—–/]\s*(\d{1,4})$');
final RegExp _numberFirst = RegExp(r'^(\d{1,4})\s+\p{L}', unicode: true);
final RegExp _numberLast = RegExp(r'\s(\d{1,4})$');

/// "Page 3", "стр. 3", with the count of pages or without, and "3 of 240".
final RegExp _labelled = RegExp(
  r'^(?:(?:page|p\.|стр\.?|с\.)\s*(\d{1,4})(?:\s*(?:of|из|/)\s*\d{1,4})?|'
  r'(\d{1,4})\s*(?:of|из)\s*\d{1,4})$',
);

/// "The Title 3 of 240": the first number is the page's.
final RegExp _countLast = RegExp(r'\s(\d{1,4})\s*(?:of|из)\s*\d{1,4}$');

/// How a number stands in a row: where only a page number does; first, before words; or last,
/// where it may be part of a heading ("Letter 1").
enum _Stands { alone, first, last }

/// A page number as a row carries it: how far it is from the page it is on.
typedef _Number = ({bool roman, int offset, _Stands stands, String rest});

/// A row at the top or bottom of a page.
final class _EdgeRow {
  _EdgeRow(this.page, this.pieces, {required this.top, required this.depth})
    : text = pieces.map((p) => p.text).join(' ').trim().replaceAll(_spaces, ' ').toLowerCase(),
      middle = pieces.first.middle,
      height = pieces.map((p) => p.height).reduce((a, b) => a > b ? a : b);

  final int page;
  final List<PdfLine> pieces;
  final bool top;
  final int depth;
  final String text;
  final double middle;
  final double height;

  late final _Number? number = _numberOf();

  _Number? _numberOf() {
    if (text.length > _numberedLength) return null;
    _Number of(String digits, _Stands stands, [String rest = '']) {
      final value = int.tryParse(digits);
      final offset = (value ?? _romanValue(digits)) - page;
      return (roman: value == null, offset: offset, stands: stands, rest: rest);
    }

    // The whole row, or a piece of it set apart from the rest.
    for (final part in <String>[text, for (final p in pieces) p.text.trim().toLowerCase()]) {
      final alone = _numberAlone.firstMatch(part) ?? _labelled.firstMatch(part);
      if (alone != null) return of(alone[1] ?? alone[2]!, _Stands.alone);
    }
    if (_numberSetOff.firstMatch(text) case final match?) {
      return of((match[1] ?? match[2])!, _Stands.alone);
    }
    if (_countLast.firstMatch(text) case final match?) return of(match[1]!, _Stands.last);
    if (_numberFirst.firstMatch(text) case final match? when !_sentenceEnd.hasMatch(text)) {
      return of(match[1]!, _Stands.first, text.substring(match[1]!.length));
    }
    if (_numberLast.firstMatch(text) case final match?) return of(match[1]!, _Stands.last);
    return null;
  }
}

/// Removes from [rows] the headers, footers and page numbers, two rows deep at each edge of a
/// page. [body] is the height of the text.
///
/// A row runs when half the pages or half those of one side, or a few pages in a row, have one
/// that says the same at that edge. It is a page number when it stands as far from its page as the
/// numbers of other pages do, so that numbers on the first pages of chapters only are found too. A
/// row in large type, or larger or further into the page than the others that say the same, is a
/// heading and stays.
void dropRunningRows(List<PdfPageLines> pages, List<List<List<PdfLine>>> rows, double body) {
  final found = <_EdgeRow>[];
  // The pages with text, the left-hand and the right-hand ones.
  final textPages = <int>[0, 0];
  for (var page = 0; page < pages.length; page++) {
    final count = rows[page].length;
    if (count == 0) continue;
    textPages[page % 2]++;
    final height = pages[page].height;
    for (final top in const <bool>[true, false]) {
      for (var depth = 0; depth < 2 && depth < count; depth++) {
        final row = _EdgeRow(
          page,
          rows[page][top ? depth : count - 1 - depth],
          top: top,
          depth: depth,
        );
        final inEdge = top ? row.middle <= height * _edge : row.middle >= height * (1 - _edge);
        if (inEdge) found.add(row);
      }
    }
  }

  // The pages that begin in the middle of a sentence: what stands at their top is no heading.
  final continued = <int>{};
  String? before;
  for (var page = 0; page < pages.length; page++) {
    if (before != null && !_sentenceEnd.hasMatch(before)) continued.add(page);
    final text = rows[page].lastWhere(
      (pieces) => _EdgeRow(page, pieces, top: false, depth: 0).number == null,
      orElse: () => const <PdfLine>[],
    );
    before = text.isEmpty ? null : text.map((piece) => piece.text.trim()).join(' ');
  }

  bool isLarge(_EdgeRow row) => row.height > body * 1.3;
  final running = <_EdgeRow>{
    ..._repeated(found.where((row) => !isLarge(row)), textPages, body),
    ..._numbered(found.where((row) => !isLarge(row)).toList(), textPages, continued, body),
  };

  // From the edge inwards, as far as rows run.
  final dropped = <(int, List<PdfLine>)>[];
  final ran = <(int, bool)>{};
  found.sort((a, b) => a.depth.compareTo(b.depth));
  for (final row in found) {
    final edge = (row.page, row.top);
    if ((row.depth == 0 || ran.contains(edge)) && running.contains(row)) {
      ran.add(edge);
      dropped.add((row.page, row.pieces));
    }
  }
  for (final (page, pieces) in dropped) {
    rows[page].remove(pieces);
  }
}

/// The rows of [found] that say what the rows of other pages say at the same edge. [textPages]
/// counts the pages of each side: a head may stand on one side only.
Iterable<_EdgeRow> _repeated(Iterable<_EdgeRow> found, List<int> textPages, double body) sync* {
  final same = <(bool, String), List<_EdgeRow>>{};
  for (final row in found) {
    if (row.text.length <= _runningLength) (same[(row.top, row.text)] ??= <_EdgeRow>[]).add(row);
  }
  for (final group in same.values) {
    final pages = <int>{for (final row in group) row.page};
    if (pages.length < 2 || (!_onHalf(pages, textPages) && !_inARow(pages))) continue;
    final middle = median(<double>[for (final row in group) row.middle]);
    final height = median(<double>[for (final row in group) row.height]);
    for (final row in group) {
      final inwards = row.top ? row.middle - middle : middle - row.middle;
      if (row.height <= height * 1.2 && inwards <= body * 0.6) yield row;
    }
  }
}

/// Whether [pages] are half of those with text, or half of one side when all are on it.
bool _onHalf(Set<int> pages, List<int> textPages) {
  final sides = <int>{for (final page in pages) page % 2};
  final of = sides.length == 1 ? textPages[sides.single] : textPages[0] + textPages[1];
  return pages.length * 2 >= of;
}

/// The rows of [found] that hold the number of their page.
Iterable<_EdgeRow> _numbered(
  List<_EdgeRow> found,
  List<int> textPages,
  Set<int> continued,
  double body,
) {
  // At the foot, a number before words that no other page has is that of a note.
  final feet = <String, Set<int>>{};
  for (final row in found) {
    if (row.number case (stands: _Stands.first, :final rest, roman: _, offset: _) when !row.top) {
      (feet[rest] ??= <int>{}).add(row.page);
    }
  }
  bool isSure(_EdgeRow row) => switch (row.number?.stands) {
    _Stands.alone => true,
    _Stands.first => row.top || feet[row.number!.rest]!.length >= 2,
    _ => false,
  };

  // The pages that agree on how page numbers count.
  final agreeing = <(bool, int), Set<int>>{};
  for (final row in found) {
    if (isSure(row)) {
      (agreeing[(row.number!.roman, row.number!.offset)] ??= <int>{}).add(row.page);
    }
  }
  bool isKnown(_Number number) => (agreeing[(number.roman, number.offset)]?.length ?? 0) >= 2;

  final sure = <_EdgeRow>[
    for (final row in found)
      if (isSure(row) && isKnown(row.number!)) row,
  ];
  if (sure.isEmpty) return _alwaysWithWords(found, textPages, continued, body);

  // A number after words counts only where the sure ones stand.
  final beside = <_EdgeRow>[];
  for (final top in const <bool>[true, false]) {
    final places = sure.where((row) => row.top == top).toList();
    if (places.isEmpty) continue;
    final middle = median(<double>[for (final row in places) row.middle]);
    final height = median(<double>[for (final row in places) row.height]);
    for (final row in found) {
      if (row.number case final number?
          when number.stands == _Stands.last && row.top == top && isKnown(number)) {
        if ((row.middle - middle).abs() <= body * 0.6 && row.height <= height * 1.2) {
          beside.add(row);
        }
      }
    }
  }
  return <_EdgeRow>[...sure, ...beside];
}

/// The numbers of a book that has none but after words: they agree on half the pages, stand in one
/// place at one size, and at least once between the halves of a sentence, where no heading does.
Iterable<_EdgeRow> _alwaysWithWords(
  List<_EdgeRow> found,
  List<int> textPages,
  Set<int> continued,
  double body,
) sync* {
  final groups = <(bool, int), List<_EdgeRow>>{};
  for (final row in found) {
    if (row.number case final number? when number.stands == _Stands.last) {
      (groups[(row.top, number.offset)] ??= <_EdgeRow>[]).add(row);
    }
  }
  for (final group in groups.values) {
    final middle = median(<double>[for (final row in group) row.middle]);
    final height = median(<double>[for (final row in group) row.height]);
    final alike = <_EdgeRow>[
      for (final row in group)
        if ((row.middle - middle).abs() <= body * 0.6 &&
            row.height <= height * 1.2 &&
            row.height * 1.2 >= height)
          row,
    ];
    final pages = <int>{for (final row in alike) row.page};
    if (pages.length >= 2 && _onHalf(pages, textPages) && pages.any(continued.contains)) {
      yield* alike;
    }
  }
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
