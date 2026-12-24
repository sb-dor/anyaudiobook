import 'dart:typed_data';

import 'package:book_reader/book_reader.dart';
import 'package:flutter_test/flutter_test.dart';

import 'book_files.dart';

/// A file of [length] zeros with [text] written at [offset].
Uint8List _withAt(int offset, String text, {int length = 200}) =>
    Uint8List(length)..setAll(offset, text.codeUnits);

void main() {
  group('bookFormat', () {
    final book = epub(documents: {'a.xhtml': xhtml('<p>Hi.</p>')});

    test('goes by the content before the extension', () {
      expect(bookFormat(book, 'txt'), BookFormat.epub);
      expect(bookFormat(utf8Bytes('%PDF-1.7\n...'), 'epub'), BookFormat.pdf);
      expect(bookFormat(utf8Bytes(fb2('<section/>')), 'txt'), BookFormat.fb2);
      expect(bookFormat(docx(paragraph('Hi.')), 'zip'), BookFormat.docx);
    });

    test('knows a zipped FB2 and a UTF-16 FB2', () {
      expect(bookFormat(zip({'Степь.fb2': fb2('<section/>')}), 'zip'), BookFormat.fb2);
      expect(bookFormat(utf16(fb2('<section/>', encoding: 'utf-16')), 'xml'), BookFormat.fb2);
    });

    test('knows a zip from its first bytes alone', () {
      expect(bookFormat(Uint8List.sublistView(book, 0, 100), 'bin'), BookFormat.epub);
      final zipped = zip({'a.fb2': fb2('<section/>' * 200)});
      expect(bookFormat(Uint8List.sublistView(zipped, 0, 60), 'zip'), BookFormat.fb2);
    });

    test('takes a plain file with the extension txt for text', () {
      expect(bookFormat(utf8Bytes('Once upon a time'), 'TXT'), BookFormat.txt);
      expect(bookFormat(cp1251('Жили-были'), '.txt'), BookFormat.txt);
      expect(bookFormat(utf16('Жили-были'), 'txt'), BookFormat.txt);
    });

    test('refuses what it does not know', () {
      final random = Uint8List.fromList(List.generate(500, (i) => (i * 131 + 7) % 256));
      expect(
        () => bookFormat(_withAt(60, 'BOOKMOBI'), 'txt'),
        throwsProblem(BookProblem.unknownKind),
      );
      expect(() => bookFormat(random, 'xyz'), throwsProblem(BookProblem.unknownKind));
      expect(() => bookFormat(random, 'txt'), throwsProblem(BookProblem.unknownKind));
      expect(() => bookFormat(Uint8List(0), 'xyz'), throwsProblem(BookProblem.unknownKind));
      expect(
        () => bookFormat(zip({'photo.jpg': 'x'}), 'zip'),
        throwsProblem(BookProblem.unknownKind),
      );
    });

    test('never takes an old Word file or RTF for text', () {
      final doc = Uint8List(200)..setAll(0, [0xD0, 0xCF, 0x11, 0xE0, 0xA1, 0xB1, 0x1A, 0xE1]);
      for (final extension in ['doc', 'docx', 'txt']) {
        expect(() => bookFormat(doc, extension), throwsProblem(BookProblem.unknownKind));
        expect(
          () => bookFormat(utf8Bytes(r'{\rtf1\ansi Hello}'), extension),
          throwsProblem(BookProblem.unknownKind),
        );
      }
    });

    test('trusts the extension of a book it cannot recognise, to report it as damaged', () {
      final broken = utf8Bytes('not a zip');
      expect(bookFormat(broken, 'epub'), BookFormat.epub);
      expect(bookFormat(broken, 'docx'), BookFormat.docx);
      expect(bookFormat(broken, 'pdf'), BookFormat.pdf);
    });
  });

  test('a problem says nothing about the book', () {
    expect(
      const BookProblemException(BookProblem.damaged).toString(),
      'BookProblemException(damaged)',
    );
  });
}
