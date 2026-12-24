import 'dart:typed_data';

import 'package:book_reader/src/raw_book.dart';
import 'package:book_reader/src/text_decoding.dart';

final RegExp _lineEnd = RegExp('\r\n|[\r\n\u2028\u2029]');

/// "Chapter" or "Глава" and a number, Arabic or Roman, alone or before a title: after a space the
/// title starts with a capital, so that "Chapter 1 was the worst" stays prose.
final RegExp _heading = RegExp(
  r'^(?:Chapter|CHAPTER|chapter|Глава|ГЛАВА|глава)\s+(?:\d+|[IVXLC]+|[ivxlc]+)'
  r'(?=$|\s*[.:)\-–—]|\s+\p{Lu})',
  unicode: true,
);

/// The longest line taken for a heading.
const int _headingLength = 120;

/// The lengths of most lines of a text wrapped by hand or by a program.
const int _minWrappedLength = 50;
const int _maxWrappedLength = 90;

/// A line that ends a sentence, its closing quotes and brackets after the mark.
final RegExp _sentenceEnd = RegExp(r'''[.!?…]["'»”’)\]]*$''');

bool _isHeading(String line) => line.length <= _headingLength && _heading.hasMatch(line);

/// Whether the lines of the file, parted into blocks by blank lines, are wrapped: then the lines
/// of a block make one paragraph.
///
/// Of the lines another follows in their block, at least two thirds have the length of a wrapped
/// line, and no more than half end a sentence, as each line of a dialogue does.
bool _isWrapped(List<String> lines) {
  var followed = 0;
  var ofWrappedLength = 0;
  var ended = 0;
  for (var i = 0; i + 1 < lines.length; i++) {
    final line = lines[i];
    final next = lines[i + 1];
    if (line.isEmpty || next.isEmpty || _isHeading(line) || _isHeading(next)) continue;
    followed++;
    if (line.length >= _minWrappedLength && line.length <= _maxWrappedLength) ofWrappedLength++;
    if (_sentenceEnd.hasMatch(line)) ended++;
  }
  return followed > 0 && ofWrappedLength * 3 >= followed * 2 && ended * 2 <= followed;
}

RawBook readTxt(Uint8List bytes) {
  final lines = <String>[for (final line in decodeText(bytes).split(_lineEnd)) line.trim()];

  // Lines are joined only in a wrapped text that blank lines part, those around it aside.
  final first = lines.indexWhere((line) => line.isNotEmpty);
  final last = lines.lastIndexWhere((line) => line.isNotEmpty);
  final joined =
      first >= 0 && lines.sublist(first, last).any((line) => line.isEmpty) && _isWrapped(lines);

  final chapters = <RawChapter>[];
  String? title;
  var paragraphs = <String>[];
  final paragraph = <String>[];

  void endParagraph() {
    if (paragraph.isNotEmpty) paragraphs.add(paragraph.join(' '));
    paragraph.clear();
  }

  void endChapter() {
    endParagraph();
    chapters.add(RawChapter(title: title, paragraphs: paragraphs));
    paragraphs = <String>[];
  }

  for (final line in lines) {
    if (line.isEmpty) {
      endParagraph();
    } else if (_isHeading(line)) {
      endChapter();
      title = line;
    } else {
      paragraph.add(line);
      if (!joined) endParagraph();
    }
  }
  endChapter();
  return RawBook(chapters: chapters);
}
