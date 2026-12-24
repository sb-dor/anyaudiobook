/// A novel typeset into pages, as PDFium reports them: justified lines as high as their letters,
/// small offsets, chapter openings with a drop capital and a page number, running heads on the
/// other pages, dialogue, rows of stars, footnotes and words cut at line ends.
library;

import 'dart:math';

import 'package:book_reader/book_reader.dart';

import 'pdf_pages.dart';

const double _charWidth = 5.3;
const double _bottom = 430;

/// The titles of the chapters, as the running heads of a manuscript give them, and how high the
/// ink of each is: lower where no letter hangs below the line.
const List<(String, double)> _titles = <(String, double)>[
  ('The Storm', 6),
  ('A Long Way Going', 7.8),
  ('Home', 6),
  ('Morning Light', 7.8),
];

const List<String> _words = <String>[
  'the', 'river', 'was', 'a', 'morning', 'and', 'nobody', 'knew', 'what', 'happened', 'there', //
  'some', 'said', 'it', 'rained', 'on', 'our', 'house', 'by', 'evening', 'we', 'were', 'alone',
  'again', 'near', 'no', 'one', 'came', 'to', 'see', 'us', 'until', 'winter', 'was', 'over', 'as',
  'you', 'may', 'suppose', 'gardens', 'slept', 'under', 'snow', 'remember', 'everything',
  'well-known', 'sorrows', 'mean', 'more', 'than', 'men', 'can', 'say', 'even', 'now',
];

/// What the book is and what reading it should give.
typedef Novel = ({List<PdfPageLines> pages, List<String> paragraphs});

/// A [rich] novel also has "Page N of M" on every page, a letter in small type that starts low and
/// runs over in every chapter, quotations inset on both sides, with first-line indents and without,
/// and notes in type only a little smaller than the text: 9 points in 10.5.
///
/// A [manuscript] is typeset as a word processor does: first lines indented 36 points, running
/// heads of the chapter's title and the page number as one piece, no numbers elsewhere, raised
/// note marks that make a note's line as high as the text's, and signatures at the right margin.
Novel typesetNovel({int chapters = 8, int seed = 1, bool rich = false, bool manuscript = false}) =>
    _Typesetter(Random(seed), rich: rich || manuscript, manuscript: manuscript).set(chapters);

/// How high the box of [text] is, and how far below the top of the capitals it starts.
(double, double) _box(String text) {
  final deep = RegExp('[gjpqy,;()рдуфцщ]').hasMatch(text);
  final tall = RegExp('[A-ZА-ЯЁbdfhklt0-9“”"?!б]').hasMatch(text);
  final top = tall ? 0.0 : 2.4;
  return ((deep ? 10.0 : 7.8) - top, top);
}

final class _Typesetter {
  _Typesetter(this._random, {required this.rich, required this.manuscript});

  final Random _random;
  final bool rich;
  final bool manuscript;
  int _chapter = 1;

  double get _indent => manuscript ? 36 : 14;

  /// The pages that a letter in small type runs over onto.
  final List<int> _letters = <int>[];
  final List<PdfPageLines> _pages = <PdfPageLines>[];
  final List<String> _paragraphs = <String>[];
  List<PdfLine> _lines = <PdfLine>[];
  double _y = 62;

  /// The footnote of the page being set, to be read after the paragraph on it.
  String? _note;
  final List<String> _notes = <String>[];
  int _noteNumber = 0;

  Novel set(int chapters) {
    for (var chapter = 1; chapter <= chapters; chapter++) {
      _chapter = chapter;
      _open(chapter);
      var hasLetter = !rich;
      for (var index = 0; index < 34; index++) {
        if (!hasLetter && _y > 340 && _y < 390) {
          hasLetter = true;
          _letter();
        }
        if (rich && (index == 5 || index == 17)) _quotation(indented: index == 17);
        if (index % 11 == 10) {
          _stars();
          _paragraph(_prose(), indent: false);
        } else if (index % 4 >= 2) {
          _paragraph(_dialogue());
        } else {
          _paragraph(_prose());
        }
      }
      _endPage();
      _flushNotes();
    }
    if (rich && !manuscript) {
      for (final (index, page) in _pages.indexed) {
        page.lines.add(
          line(
            'Page ${index + 1} of ${_pages.length}',
            504,
            left: 150,
            width: 60,
            height: 6.1,
            size: 9,
          ),
        );
      }
    }
    return (pages: _pages, paragraphs: _paragraphs);
  }

  String _word() => _words[_random.nextInt(_words.length)];

  String _sentence(int length) {
    final words = <String>[for (var i = 0; i < length; i++) _word()];
    final first = words.first;
    words.first = '${first[0].toUpperCase()}${first.substring(1)}';
    return '${words.join(' ')}${const ['.', '.', '?', '!'][_random.nextInt(4)]}';
  }

  String _prose() =>
      <String>[for (var i = 0; i < 2 + _random.nextInt(4); i++) _sentence(5 + _random.nextInt(9))]
          .join(' ');

  String _dialogue() => '“${_sentence(1 + _random.nextInt(4))}”';

  void _add(String text, double left, double width, {double? height, double? top, double? size}) {
    final (boxHeight, offset) = _box(text);
    final jitter = _random.nextInt(3) * 0.2;
    _lines.add(
      line(
        text,
        (top ?? _y + offset) + jitter,
        left: left,
        width: width,
        height: height ?? boxHeight,
        size: size,
      ),
    );
  }

  void _open(int chapter) {
    final number = const ['I', 'II', 'III', 'IV', 'V', 'VI', 'VII', 'VIII'][chapter - 1];
    _add('CHAPTER $number', 110, 140, height: 15, top: 80, size: 20);
    _paragraphs.add('CHAPTER $number');
    _y = 150;
    final rest = 'he ${_word()} ${_word()} ${_sentence(30).toLowerCase()} ${_sentence(9)}';
    _paragraph('T$rest', dropCapital: true);
  }

  String _long() =>
      <String>[for (var i = 0; i < 9; i++) _sentence(8 + _random.nextInt(6))].join(' ');

  void _letter() {
    final page = _pages.length;
    _y += 8;
    _paragraph(_long(), size: 0.75, linePitch: 11);
    _y += 8;
    if (_pages.length > page) _letters.add(page);
  }

  void _quotation({required bool indented}) {
    _y += 8;
    for (var i = 0; i < (indented ? 2 : 1); i++) {
      _paragraph(_long(), indent: indented, inset: 25);
    }
    if (manuscript) _signature();
    _y += 8;
  }

  void _signature() {
    if (_y > _bottom) {
      _endPage();
      _flushNotes();
    }
    _add('Your Anna', margin + fullWidth - 48, 48);
    _paragraphs.add('Your Anna');
    _y += pitch;
  }

  void _stars() {
    if (_y + 3 * pitch > _bottom) {
      _endPage();
      _flushNotes();
    }
    _add('* * *', 166, 20, height: 4.5, top: _y + 6);
    _y += 2 * pitch;
  }

  void _paragraph(
    String text, {
    bool indent = true,
    bool dropCapital = false,
    double inset = 0,
    double size = 1,
    double linePitch = pitch,
  }) {
    final words = text.split(' ');
    var index = 0;
    var row = 0;
    String? carried;
    while (index < words.length || carried != null) {
      if (_y > _bottom) {
        _endPage();
        if (row == 0) _flushNotes();
      }
      final besideCapital = dropCapital && row < 3;
      final left = besideCapital
          ? margin + 28
          : margin + inset + (row == 0 && indent ? _indent : 0);
      final room = margin + fullWidth - inset - (dropCapital && row == 0 ? margin : left);
      final fits = (room / (_charWidth * size)).floor();
      var set = carried ?? '';
      carried = null;
      while (index < words.length) {
        final word = words[index];
        final next = set.isEmpty ? word : '$set $word';
        if (next.length <= fits) {
          set = next;
          index++;
          continue;
        }
        // Cut the word at its hyphen, or in the middle of a long one.
        final at = word.indexOf('-') + 1;
        final cut = at > 0 ? at : (word.length >= 8 ? word.length ~/ 2 : 0);
        final head = cut == 0 ? '' : '${word.substring(0, cut)}${at > 0 ? '' : '-'}';
        if (head.isNotEmpty && RegExp(r'^\p{Ll}', unicode: true).hasMatch(word.substring(cut))) {
          final cutLine = set.isEmpty ? head : '$set $head';
          if (cutLine.length <= fits) {
            set = cutLine;
            carried = word.substring(cut);
            index++;
          }
        }
        break;
      }
      final last = index >= words.length && carried == null;
      final width = last ? set.length * _charWidth * size : room;
      if (dropCapital && row == 0) {
        _add('${set[0]} ${set.substring(1)}', margin + 1, width - 1, height: 31.6, top: _y);
      } else {
        _add(set, left, width, height: size == 1 ? null : _box(set).$1 * size, size: 11 * size);
      }
      _y += linePitch;
      row++;
      // A note now and then, on a page that a paragraph runs over.
      if (_note == null && size == 1 && _pages.length % 5 == 2 && row == 1) _note = _sentence(12);
    }
    _paragraphs.add(text);
    _flushNotes();
  }

  void _flushNotes() {
    _paragraphs.addAll(_notes);
    _notes.clear();
  }

  void _endPage() {
    final page = _pages.length;
    if (_lines.first.height == 15) {
      // A rich novel counts every page at the end; a manuscript counts no opening page.
      if (!rich) _lines.add(folio('${page + 1}'));
    } else if (manuscript) {
      final (title, height) = _titles[(_chapter - 1) % _titles.length];
      _lines.add(line('$title ${page + 1}', 28.9, width: 120, height: height, size: 9));
    } else if (page.isEven) {
      _lines.add(head('THE LONG ROAD'));
    } else {
      _lines.add(head('A STUDY OF MORNINGS', left: 210, width: 110));
    }
    if (_note case final String text) {
      _noteNumber++;
      final note = '$_noteNumber $text';
      final at = note.lastIndexOf(' ', min(50, note.length - 1));
      _lines
        ..add(
          line(
            note.substring(0, at),
            468.4,
            width: 230,
            height: manuscript ? 10 : (rich ? 8.6 : 7.3),
            size: rich ? 9.4 : 8,
          ),
        )
        ..add(
          line(
            note.substring(at + 1),
            479.4,
            width: 90,
            height: rich ? 6.7 : 5.7,
            size: rich ? 9.4 : 8,
          ),
        );
      _notes.add(note);
      _note = null;
    }
    _pages.add(pageOf(_lines));
    _lines = <PdfLine>[];
    _y = 62;
  }
}
