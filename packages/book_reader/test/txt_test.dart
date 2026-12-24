import 'dart:typed_data';

import 'package:book_reader/book_reader.dart';
import 'package:enough_convert/windows.dart';
import 'package:flutter_test/flutter_test.dart';

import 'book_files.dart';

BookText read(Uint8List bytes, {String fileName = 'story.txt'}) =>
    readBook(bytes, BookFormat.txt, fileName: fileName);

BookText readText(String text, {String fileName = 'story.txt'}) =>
    read(utf8Bytes(text), fileName: fileName);

/// [count] sentences in paragraphs of ten.
String sentences(int count, String sentence) =>
    [for (var i = 0; i < count; i += 10) List.filled(10, sentence).join(' ')].join('\n\n');

void main() {
  group('TXT', () {
    const russian = 'Глава 1\n\nОн ушёл.';

    for (final (name, bytes) in [
      ('UTF-8', utf8Bytes(russian)),
      ('UTF-8 with a mark', utf8Bytes('\uFEFF$russian')),
      ('UTF-16LE', utf16(russian)),
      ('UTF-16BE', utf16(russian, endian: Endian.big)),
      ('Windows-1251', cp1251(russian)),
      ('CRLF', utf8Bytes(russian.replaceAll('\n', '\r\n'))),
      ('CR', utf8Bytes(russian.replaceAll('\n', '\r'))),
    ]) {
      test('reads $name', () {
        final book = read(bytes);
        expect(titles(book), ['Глава 1']);
        expect(book.chapters.single.titleSpoken, isTrue);
        expect(sentencesOf(book.chapters.single), ['Глава 1', 'Он ушёл.']);
        expect(book.language, 'ru');
      });
    }

    test('takes a single-byte text with a few high bytes for no UTF-8', () {
      final text = '${'He went on. ' * 30}She didn’t mind — not at all.';
      for (final bytes in [const Windows1252Codec().encode(text), cp1251(text)]) {
        final book = read(Uint8List.fromList(bytes));
        expect(sentencesOf(book.chapters.single).last, 'She didn’t mind — not at all.');
      }
    });

    test('reads Windows-1251 with stray zero bytes', () {
      final book = read(Uint8List.fromList([...cp1251('Он ушёл.'), 0, ...cp1251(' Да.')]));
      expect(sentencesOf(book.chapters.single), ['Он ушёл.', 'Да.']);
    });

    test('is named by its file, has no author', () {
      final book = readText('Hello.', fileName: '/books/My story.v2.TXT');
      expect(book.title, 'My story.v2');
      expect(book.author, isNull);
      expect(book.language, 'na');
      expect(titles(book), ['My story.v2']);
      expect(book.chapters.single.titleSpoken, isFalse);
      expect(sentencesOf(book.chapters.single), ['Hello.']);
    });

    test('joins the lines of a hard-wrapped text, parted by blank lines', () {
      final book = readText(
        'CHAPTER I\n\n'
        'It is a truth universally acknowledged, that a single man in\n'
        'possession of a good fortune, must be in want of a wife. However\n'
        'little known the feelings or views of such a man may be on his\n'
        'first entering a neighbourhood.\n \t\n'
        '"My dear Mr. Bennet," said his lady to him one day, "have you\n'
        'heard that Netherfield Park is let at last?" Mr. Bennet replied\n'
        'that he had not.\n\n\n'
        'She said no more.\n',
      );
      expect(titles(book), ['CHAPTER I']);
      final paragraphs = book.chapters.single.paragraphs;
      expect(paragraphs, hasLength(4));
      expect(paragraphs[1], hasLength(2));
      expect(paragraphs[1].first, contains('man in possession of'));
      expect(paragraphs[2].last, 'Mr. Bennet replied that he had not.');
    });

    test('takes every line for a paragraph when blank lines stand only around headings', () {
      final long = 'She walked on and on, and the road ran ahead of her between the fields. ' * 3;
      final book = readText('Chapter 1\n\n$long\nHe waited\n$long\n\nChapter 2\n\n$long\nEnd');
      expect(book.chapters[0].paragraphs, hasLength(4));
      expect(book.chapters[0].paragraphs[2], ['He waited']);
      expect(book.chapters[1].paragraphs, hasLength(3));
    });

    test('keeps lines of dialogue apart', () {
      for (final lines in [
        ['— Ты куда?', '— Домой.', '— Так рано?', '— Пора.'],
        [
          '"I never thought that you would come back to this house," he said.',
          '"Neither did I, and I am not at all sure that I ought to have," said she.',
          '"Then why are you standing on my doorstep in the pouring rain today?"',
          '"Because there is nowhere else in the whole world for me to stand."',
        ],
      ]) {
        final book = readText('${lines.join('\n')}\n\nThe end.');
        expect(book.chapters.single.paragraphs, hasLength(5), reason: lines.first);
      }
    });

    test('reads UTF-8 with a stray byte or a cut last letter as UTF-8', () {
      final text = utf8Bytes('Глава 1\n\n${'Он ушёл и не вернулся. ' * 20}');
      for (final bytes in [
        Uint8List.fromList([...text.take(60), 0xFF, ...text.skip(60)]),
        Uint8List.fromList([...text, 0xD0]),
      ]) {
        final book = read(bytes);
        expect(titles(book), ['Глава 1']);
        expect(sentencesOf(book.chapters.single).last, startsWith('Он ушёл и не вернулся.'));
      }
    });

    test('makes every line a paragraph when there are no blank lines', () {
      final book = readText('One\ntwo\nthree.\n');
      expect(book.chapters.single.paragraphs, [
        ['One'],
        ['two'],
        ['three.'],
      ]);
    });

    test('drops soft hyphens and collapses white space', () {
      final book = readText('A  soft\u00AD ware\u200B\u00A0 \t day.');
      expect(sentencesOf(book.chapters.single), ['A soft ware day.']);
    });

    test('starts chapters at numbered headings, with Arabic or Roman numbers', () {
      final book = readText(
        'Preface.\nCHAPTER I\nIt began.\nChapter 2. The sea\nIt went on.\n'
        'Глава III — Конец\nThe end.',
      );
      expect(titles(book), ['story', 'CHAPTER I', 'Chapter 2. The sea', 'Глава III — Конец']);
      expect(book.chapters[0].titleSpoken, isFalse);
      expect(sentencesOf(book.chapters[2]), ['Chapter 2. The sea', 'It went on.']);
    });

    test('takes a number written in words, or prose, for no heading', () {
      final book = readText('Глава первая\nChapter one\nChapter 1 was the worst.\nChapter I am.');
      expect(titles(book), ['story']);
    });

    test('leaves out headings with no text, as in a list of contents', () {
      final book = readText('Chapter 1\nChapter 2\nChapter 1\n\nText.');
      expect(titles(book), ['Chapter 1']);
    });

    test('speaks a title once when the text repeats its line', () {
      final book = readText('Chapter 1\n\nCHAPTER 1\n\nText.');
      expect(titles(book), ['CHAPTER 1']);
      expect(sentencesOf(book.chapters.single), ['CHAPTER 1', 'Text.']);
    });

    test('says no text for a book of spaces and marks', () {
      expect(() => readText('  \n\n \t * * * \n'), throwsProblem(BookProblem.noText));
      expect(() => read(Uint8List(0)), throwsProblem(BookProblem.noText));
      expect(() => readText('Chapter 1\n\nChapter 2\n'), throwsProblem(BookProblem.noText));
    });

    test('cuts a long book without chapters into parts at paragraph ends', () {
      final book = readText(sentences(4500, 'It rained.'));
      expect(titles(book), ['Part 1', 'Part 2', 'Part 3']);
      expect([for (final chapter in book.chapters) sentencesOf(chapter).length], [2000, 2000, 500]);
      expect(book.chapters.any((chapter) => chapter.titleSpoken), isFalse);
    });

    test('names the parts of a Russian book in Russian', () {
      final book = readText(sentences(2010, 'Шёл дождь.'));
      expect(titles(book), ['Часть 1', 'Часть 2']);
    });

    test('keeps a book of 2,000 sentences whole, and a long one with chapters uncut', () {
      expect(titles(readText(sentences(2000, 'It rained.'))), ['story']);
      final book = readText('Chapter 1\n\n${sentences(2500, 'It rained.')}\n\nChapter 2\n\nEnd.');
      expect(titles(book), ['Chapter 1', 'Chapter 2']);
    });

    test('keeps a spoken title when a single chapter is cut into parts', () {
      final book = readText('Chapter 1\n\n${sentences(2500, 'It rained.')}');
      expect(titles(book), ['Part 1', 'Part 2']);
      expect(sentencesOf(book.chapters.first).first, 'Chapter 1');
    });
  });
}
