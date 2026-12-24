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

RawBook readTxt(Uint8List bytes) {
  final lines = <String>[for (final line in decodeText(bytes).split(_lineEnd)) line.trim()];

  // Whether blank lines part the paragraphs: those before and after the text do not count.
  final first = lines.indexWhere((line) => line.isNotEmpty);
  final last = lines.lastIndexWhere((line) => line.isNotEmpty);
  final spaced = first >= 0 && lines.sublist(first, last).any((line) => line.isEmpty);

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
    } else if (line.length <= _headingLength && _heading.hasMatch(line)) {
      endChapter();
      title = line;
    } else {
      paragraph.add(line);
      if (!spaced) endParagraph();
    }
  }
  endChapter();
  return RawBook(chapters: chapters);
}
