import 'package:book_reader/src/pdf_book.dart';
import 'package:book_reader/src/pdf_drop_capitals.dart';
import 'package:book_reader/src/pdf_footnotes.dart';
import 'package:book_reader/src/pdf_rows.dart';
import 'package:book_reader/src/pdf_words.dart';

final RegExp _word = RegExp(r'[\p{L}\p{N}]+', unicode: true);

final RegExp sentenceEnd = RegExp(r'''[.!?…:]["'»”’)\]]*$''');

/// The words of [text] in lower case.
String wordsOf(String text) => _word.allMatches(text.toLowerCase()).map((m) => m[0]).join(' ');

/// The sizes of the text of a book, to tell what differs from them.
final class _Sizes {
  factory _Sizes.of(List<Block> blocks) {
    final pitches = <double>[];
    final heights = <double>[];
    final lefts = <(int, int), List<double>>{};
    final rights = <(int, int), List<double>>{};
    for (final (:page, :column, :lines, pageHeight: _) in blocks) {
      var left = lines.first.left;
      var right = lines.first.right;
      for (final (index, line) in lines.indexed) {
        heights.add(line.height);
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
    final body = median(heights);
    return _Sizes._(
      body: body,
      pitch: pitches.length < 3 ? body * 1.2 : median(pitches),
      lefts: lefts.map((key, value) => MapEntry(key, median(value))),
      rights: rights.map((key, value) => MapEntry(key, median(value))),
    );
  }

  _Sizes._({required this.body, required this.pitch, required this.lefts, required this.rights});

  /// The height of a line of text.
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
    for (final (at, block) in blocks.indexed) {
      final note = footnoteStart(
        block.lines,
        next: at + 1 < blocks.length ? blocks[at + 1].lines : const <PdfLine>[],
        body: sizes.body,
        pitch: sizes.pitch,
        pageHeight: block.pageHeight,
      );
      for (var index = 0; index < note; index++) {
        result._add(block, index, sizes, headings);
      }
      result._notes.addAll(footnotesOf(block.lines.sublist(note), words));
    }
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

  /// Whether the next line starts a paragraph whatever it looks like.
  bool _lastStandsAlone = false;

  /// Where the drop capital ends that the lines now read stand beside.
  double _capitalBottom = 0;

  void _add(Block block, int index, _Sizes sizes, Map<int, List<String>> titles) {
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
      final taller =
          !beside &&
          (line.height > body * 1.4 || last.height > body * 1.4) &&
          (line.height - last.height).abs() > body * 0.2;
      final indented =
          !beside &&
          line.left - sizes.lefts[(block.page % 2, block.column)]! > body * 0.8 &&
          !(_lastIsFull &&
              sizes.sameIndent(line, last) &&
              (!endsSentence || _inQuotation(block, index, sizes)));
      starts =
          taller ||
          indented ||
          (!newBlock && line.top - last.top > sizes.pitch * 1.5) ||
          (newBlock && endsSentence && !_lastIsFull) ||
          (block.page != _lastPage && endsSentence && titles.containsKey(block.page));
      // A word cut in two is not parted, unless the type changes.
      if (before.endsWith('\u00AD') || PdfWords.isCut(before)) {
        starts =
            line.height > body * 1.4 ||
            (line.height < body * smallType && line.top - last.top > sizes.pitch * 1.3);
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

    if (line.height > body * dropCapitalHeight) {
      _capitalBottom = line.top + line.height;
    } else if (index == 0) {
      _capitalBottom = 0;
    }
    _last = line;
    _lastPage = block.page;
    _lastIsFull = sizes.isFull(line, block);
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
