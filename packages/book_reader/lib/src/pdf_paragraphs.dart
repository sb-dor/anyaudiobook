import 'dart:math' as math;

import 'package:book_reader/src/pdf_book.dart';
import 'package:book_reader/src/pdf_drop_capitals.dart';
import 'package:book_reader/src/pdf_footnotes.dart';
import 'package:book_reader/src/pdf_rows.dart';
import 'package:book_reader/src/pdf_words.dart';

final RegExp _word = RegExp(r'[\p{L}\p{N}]+', unicode: true);

final RegExp sentenceEnd = RegExp(r'''[.!?…:]["'»”’)\]]*$''');

final RegExp _lowerStart = RegExp(r'^\p{Ll}', unicode: true);

/// Text this far in from both margins is a quotation, a letter or the like, with margins of its
/// own.
const double _inset = 24;

/// Type over this share of that of the text is large: a heading.
const double _largeType = 1.25;

/// A first line stands this far in, in sizes of type: many books indent by less than one, and the
/// ink of a wide face says a larger size than its type has.
const double _firstIndent = 0.6;

/// How a line stands to the margins of the text it is part of: [indent] from the left one, [short]
/// of the right one. [inset] tells the quotations apart, 0 for the text around them.
typedef _Place = ({double indent, double short, int inset});

/// The one of [indents] that most of them are near, the smallest of those.
double _mostShared(List<double> indents, double body) {
  var best = 0.0;
  var most = 0;
  for (final indent in indents..sort()) {
    final near = indents.where((other) => (other - indent).abs() < body / 2).length;
    if (near > most) {
      best = indent;
      most = near;
    }
  }
  return best;
}

/// Where each of [lines] stands. A quotation is three lines or more that keep in from both sides,
/// two of them full and going on in the same place, where most of them start.
List<_Place> _places(List<(Block, int)> lines, _Sizes sizes) {
  final places = <_Place>[
    for (final (block, index) in lines)
      (
        indent: block.lines[index].left - sizes.lefts[(block.page % 2, block.column)]!,
        short: sizes.rights[(block.page % 2, block.column)]! - block.lines[index].right,
        inset: 0,
      ),
  ];
  String text(int i) => lines[i].$1.lines[lines[i].$2].text.trim();

  var from = 0;
  var found = 0;
  while (from < places.length) {
    var to = from;
    var right = double.infinity;
    while (to < places.length && places[to].indent >= _inset && places[to].short >= _inset) {
      if (places[to].short < right) right = places[to].short;
      to++;
    }
    bool isFull(int i) => places[i].short - right <= sizes.body * 2;
    // Short lines before the first full one, and all but one after the last, are not of it:
    // dialogue indented as far.
    var first = from;
    while (first < to && !isFull(first)) {
      first++;
    }
    var end = to;
    while (end - 2 >= first && !isFull(end - 2)) {
      end--;
    }
    final left = _mostShared(<double>[
      for (var i = first; i < end; i++) places[i].indent,
    ], sizes.body);
    bool isBase(int i) => places[i].indent - left < sizes.body / 2;
    // Lines of verse begin with capitals: prose goes on in small letters.
    var isProse = false;
    for (var i = first; i + 2 < end && !isProse; i++) {
      isProse =
          isFull(i) &&
          isFull(i + 1) &&
          isBase(i + 1) &&
          isBase(i + 2) &&
          (_lowerStart.hasMatch(text(i + 1)) || _lowerStart.hasMatch(text(i + 2)));
    }
    if (isProse) {
      found++;
      for (var i = first; i < end; i++) {
        places[i] = (indent: places[i].indent - left, short: places[i].short - right, inset: found);
      }
    }
    from = to == from ? from + 1 : to;
  }
  return places;
}

/// The words of [text] in lower case.
String wordsOf(String text) => _word.allMatches(text.toLowerCase()).map((m) => m[0]).join(' ');

/// The sizes of the text of a book, to tell what differs from them.
final class _Sizes {
  factory _Sizes.of(List<Block> blocks) {
    final pitches = <double>[];
    final lefts = <(int, int), List<double>>{};
    final rights = <(int, int), List<double>>{};
    for (final (:page, :column, :lines, pageHeight: _) in blocks) {
      var left = lines.first.left;
      var right = lines.first.right;
      for (final (index, line) in lines.indexed) {
        if (line.left < left) left = line.left;
        if (line.right > right) right = line.right;
        if (index > 0 && line.top > lines[index - 1].top) {
          pitches.add(line.top - lines[index - 1].top);
        }
      }
      // Left and right pages have margins of their own.
      (lefts[(page % 2, column)] ??= <double>[]).add(left);
      (rights[(page % 2, column)] ??= <double>[]).add(right);
    }
    final body = bodySize(blocks.expand((block) => block.lines));
    return _Sizes._(
      body: body,
      pitch: pitches.length < 3 ? body * 1.2 : median(pitches),
      lefts: lefts.map((key, value) => MapEntry(key, median(value))),
      rights: rights.map((key, value) => MapEntry(key, median(value))),
    );
  }

  _Sizes._({required this.body, required this.pitch, required this.lefts, required this.rights});

  /// The size of the type of the text.
  final double body;

  /// From the top of a line to the top of the next.
  final double pitch;

  /// The margins, by the side of the page and the column.
  final Map<(int, int), double> lefts;
  final Map<(int, int), double> rights;

  bool isFull(PdfLine line, Block block) =>
      line.right >= rights[(block.page % 2, block.column)]! - body * 2;

  bool sameIndent(PdfLine a, PdfLine b) => (a.left - b.left).abs() < body / 2;
}

/// The paragraphs that the lines of the book make.
final class Paragraphs {
  Paragraphs._(this._words);

  /// Joins the lines of [blocks]. The headings of the chapters in [entries] stand alone, and a
  /// footnote follows the paragraph that runs over its page.
  factory Paragraphs.of(List<Block> blocks, List<PdfOutlineEntry> entries, PdfWords words) {
    final result = Paragraphs._(words);
    final headings = <int, List<String>>{};
    for (final entry in entries) {
      (headings[entry.page] ??= <String>[]).add(wordsOf(entry.title));
    }
    final sizes = _Sizes.of(blocks);
    // The lines of the text, and the footnotes of each page by the last line before them.
    final lines = <(Block, int)>[];
    final notes = <int, List<String>>{};
    for (final (at, block) in blocks.indexed) {
      final note = footnoteStart(
        block.lines,
        next: at + 1 < blocks.length ? blocks[at + 1].lines : const <PdfLine>[],
        body: sizes.body,
        pitch: sizes.pitch,
        pageHeight: block.pageHeight,
      );
      for (var index = 0; index < note; index++) {
        lines.add((block, index));
      }
      (notes[lines.length] ??= <String>[]).addAll(footnotesOf(block.lines.sublist(note), words));
    }
    final places = _places(lines, sizes);
    for (final (at, (block, index)) in lines.indexed) {
      result
        .._notes.addAll(notes[at] ?? const <String>[])
        .._add(block, index, places[at], sizes, headings);
    }
    result._notes.addAll(notes[lines.length] ?? const <String>[]);
    result._end();
    return result;
  }

  final PdfWords _words;

  final List<String> texts = <String>[];

  /// The page each of [texts] starts on.
  final List<int> pages = <int>[];

  /// The paragraph that is the heading of a chapter, by its page and words.
  final Map<(int, String), int> headings = <(int, String), int>{};

  /// The paragraph being joined, a piece for each line.
  final List<String> _text = <String>[];
  int _startPage = 0;

  /// The footnotes waiting for the paragraph to end.
  final List<String> _notes = <String>[];

  /// The line added last and where it stands.
  PdfLine? _last;
  int _lastPage = 0;
  bool _lastIsFull = false;
  int _lastInset = 0;

  /// Whether the next line starts a paragraph whatever it looks like.
  bool _lastStandsAlone = false;

  /// Where the drop capital ends that the lines now read stand beside.
  double _capitalBottom = 0;

  void _add(Block block, int index, _Place place, _Sizes sizes, Map<int, List<String>> titles) {
    final line = block.lines[index];
    final text = line.text.trim();
    final words = wordsOf(text);
    final isHeading = words.isNotEmpty && (titles[block.page]?.contains(words) ?? false);
    // A row of stars and the like.
    final isOrnament = words.isEmpty;
    final last = _last;
    final body = sizes.body;

    var starts = true;
    if (last != null && !_lastStandsAlone && !isHeading && !isOrnament) {
      final before = _text.last;
      final endsSentence = sentenceEnd.hasMatch(before);
      final newBlock = index == 0;
      // A line that starts above the foot of a drop capital stands beside it.
      final beside = !newBlock && line.top < _capitalBottom - 1;
      final lastBeside = !newBlock && last.top < _capitalBottom - 1;
      final size = line.size;
      final lastSize = last.size;
      final taller =
          !beside &&
          size != null &&
          lastSize != null &&
          math.max(size, lastSize) > body * _largeType &&
          (size - lastSize).abs() > body * 0.2;
      final indented =
          !beside &&
          place.indent > body * _firstIndent &&
          !(_lastIsFull &&
              !lastBeside &&
              sizes.sameIndent(line, last) &&
              (!endsSentence || _inQuotation(block, index, sizes)));
      starts =
          taller ||
          place.inset != _lastInset ||
          indented ||
          (!newBlock && line.top - last.top > sizes.pitch * 1.5) ||
          (newBlock && endsSentence && !_lastIsFull) ||
          (block.page != _lastPage && endsSentence && titles.containsKey(block.page));
      // A word cut in two is not parted, unless the type changes.
      if (before.endsWith('\u00AD') || PdfWords.isCut(before)) {
        starts =
            size != null &&
            (size > body * _largeType ||
                (size < body * smallType && line.top - last.top > sizes.pitch * 1.3));
      }
    }

    if (starts) {
      _end();
      _startPage = block.page;
      if (isHeading) headings[(block.page, words)] ??= texts.length;
      _text.add(text);
    } else {
      _words.addLine(_text, text);
    }

    final next = block.lines.elementAtOrNull(index + 1);
    if (next != null && standsBesideCapital(next, line, body)) {
      _capitalBottom = line.top + line.height;
    } else if (index == 0) {
      _capitalBottom = 0;
    }
    _last = line;
    _lastPage = block.page;
    _lastIsFull = place.short <= body * 2;
    _lastInset = place.inset;
    _lastStandsAlone = isHeading || isOrnament;
  }

  /// Whether the line [index] of [block] is one of three or more with its indent, one after the
  /// other, none of which ends short before the last.
  bool _inQuotation(Block block, int index, _Sizes sizes) {
    final lines = block.lines;
    var from = index;
    while (from > 0 && sizes.sameIndent(lines[from - 1], lines[index])) {
      from--;
    }
    var to = index;
    while (to + 1 < lines.length && sizes.sameIndent(lines[to + 1], lines[index])) {
      to++;
    }
    return to - from >= 2 && lines.sublist(from, to).every((line) => sizes.isFull(line, block));
  }

  /// Ends the paragraph being joined, and adds the footnotes that waited for it.
  void _end() {
    if (_text.isEmpty) return;
    texts.add(_text.join());
    pages.add(_startPage);
    _text.clear();
    for (final note in _notes) {
      texts.add(note);
      pages.add(_startPage);
    }
    _notes.clear();
  }
}
