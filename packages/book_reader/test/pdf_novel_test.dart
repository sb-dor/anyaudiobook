import 'package:book_reader/book_reader.dart';
import 'package:flutter_test/flutter_test.dart';

import 'pdf_novel.dart';
import 'pdf_pages.dart';

void main() {
  for (final seed in [1, 2, 3, 4, 5]) {
    test('every word of a typeset novel is read once, in order, in its paragraph ($seed)', () {
      final (:pages, :paragraphs) = typesetNovel(seed: seed);
      expect(pages.length, greaterThan(30));
      final set = <String>[for (final page in pages) ...page.lines.map((line) => line.text)];
      expect(set, contains('* * *'));
      expect(set.where((text) => text.endsWith('-')), isNotEmpty);
      expect(paragraphs.where((text) => text.startsWith(RegExp(r'\d'))), isNotEmpty);
      // A row of stars has no words and is not read.
      expect(paragraphsOf(pages), paragraphs);
    });
  }

  for (final seed in [1, 2, 3, 4, 5]) {
    test('so is every word of one with letters, quotations and counted pages ($seed)', () {
      final (:pages, :paragraphs) = typesetNovel(seed: seed, rich: true);
      final set = <PdfLine>[for (final page in pages) ...page.lines];
      expect(set.where((line) => line.left == margin + 25 && line.height > 7), isNotEmpty);
      expect(set.where((line) => line.left == margin + 25 + 14), isNotEmpty);
      // Some letter runs from the foot of a page onto the next.
      expect(
        pages.where((page) => page.lines.first.top < 70 && page.lines.first.height < 8),
        isNotEmpty,
      );
      expect(paragraphsOf(pages), paragraphs);
    });
  }

  for (final seed in [1, 2, 3, 4, 5]) {
    test('so is every word of a manuscript ($seed)', () {
      final (:pages, :paragraphs) = typesetNovel(seed: seed, manuscript: true);
      final set = <PdfLine>[for (final page in pages) ...page.lines];
      expect(set.where((line) => line.left == margin + 36), isNotEmpty);
      expect(set.where((line) => line.text == 'Your Anna'), isNotEmpty);
      expect(set.where((line) => line.text.startsWith('The Storm ')), isNotEmpty);
      expect(paragraphsOf(pages), paragraphs);
    });
  }

  test('a page of a Russian novel', () {
    PdfLine at(String text, int row, {bool indented = false, double? width, double height = 10}) =>
        line(
          text,
          62 + row * pitch,
          left: indented ? margin + 14 : margin,
          width: width ?? (indented ? fullWidth - 14 : fullWidth),
          height: height,
        );
    expect(
      paragraphsOf([
        pageOf([
          line('Г ород спал, и только в одном окне ещё горел', 62, width: 279, height: 31.6),
          line('свет. Кто-то ходил по комнате из угла в угол, по-', 76, left: 68, width: 252),
          line('том остановился и долго смотрел на улицу из-', 90, left: 68, width: 252),
          at('за шторы.', 3, width: 60),
          at('— Кто там? — спросил он.', 4, indented: true, width: 130),
          at('— Это я.', 5, indented: true, width: 50, height: 7.8),
          at('— Входи, раз пришёл, только тихо, по-', 6, indented: true),
          at('жалуйста, дети спят, и по-прежнему болен дед.', 7, width: 250),
          line('* * *', 180, left: 166, width: 20, height: 4.5),
          at('Утром он ушёл, не простившись ни с кем из нас.', 10),
        ]),
      ]),
      [
        'Город спал, и только в одном окне ещё горел свет. Кто-то ходил по комнате из угла в угол, потом остановился и долго смотрел на улицу из-за шторы.',
        '— Кто там? — спросил он.',
        '— Это я.',
        '— Входи, раз пришёл, только тихо, пожалуйста, дети спят, и по-прежнему болен дед.',
        'Утром он ушёл, не простившись ни с кем из нас.',
      ],
    );
  });
}
