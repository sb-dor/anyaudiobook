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

    /// The header before an entry, claiming a name of [length] bytes, without the entry.
    List<int> localHeader(int length) => <int>[
      0x50, 0x4B, 3, 4, ...List.filled(22, 0), length & 0xFF, length >> 8, 0, 0, //
    ];

    test('goes by the directory of a zip, not by what its entries hold', () {
      final inside = [...localHeader(17), ...'word/document.xml'.codeUnits];
      // `mimetype` is stored as it is, so the header inside it is there to be found.
      final zipped = zip({'mimetype': inside, 'photo.jpg': 'x'});
      expect(() => bookFormat(zipped, 'zip'), throwsProblem(BookProblem.unknownKind));
    });

    test('takes the first bytes of a hostile zip for no more than they are', () {
      // Every header claims the longest name there is, over all those after it.
      final bytes = Uint8List.fromList([for (var i = 0; i < 15000; i++) ...localHeader(0xFFFF)]);
      final watch = Stopwatch()..start();
      expect(() => bookFormat(bytes, 'zip'), throwsProblem(BookProblem.unknownKind));
      expect(watch.elapsed, lessThan(const Duration(seconds: 5)));
      // A header within a name is part of the name.
      final nested = [...localHeader(36), ...localHeader(5), ...'a.fb2x'.codeUnits];
      expect(
        () => bookFormat(Uint8List.fromList(nested), 'zip'),
        throwsProblem(BookProblem.unknownKind),
      );
    });

    test('passes over what macOS adds to a zip', () {
      final zipped = zip({
        '__MACOSX/._book.fb2': 'junk',
        '._other.fb2': 'junk',
        'book.fb2': fb2('<section><p>Раз.</p></section>'),
        '__MACOSX/word/document.xml': 'junk',
      });
      expect(bookFormat(zipped, 'zip'), BookFormat.fb2);
      expect(bookFormat(Uint8List.sublistView(zipped, 0, 200), 'zip'), BookFormat.fb2);
      final book = readBook(zipped, BookFormat.fb2, fileName: 'book.fb2.zip');
      expect(book.title, 'Степь');
    });

    test('says locked for a Word file with a password, which is no zip', () {
      final name = [
        for (final unit in 'EncryptedPackage'.codeUnits) ...[unit, 0],
      ];
      final doc = Uint8List(3000)
        ..setAll(0, [0xD0, 0xCF, 0x11, 0xE0, 0xA1, 0xB1, 0x1A, 0xE1])
        ..setAll(1024, name);
      expect(() => bookFormat(doc, 'docx'), throwsProblem(BookProblem.locked));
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

    test('takes what is not binary for text where there is no ending, or only .bin', () {
      final text = utf8Bytes('Call me Ishmael.\n');
      expect(bookFormat(text, ''), BookFormat.txt);
      expect(bookFormat(text, '.bin'), BookFormat.txt);
      // The content still decides first, and what is binary stays unknown.
      expect(bookFormat(utf8Bytes('%PDF-1.7\n...'), ''), BookFormat.pdf);
      expect(bookFormat(utf8Bytes(fb2('<section/>')), '.bin'), BookFormat.fb2);
      final random = Uint8List.fromList(List.generate(500, (i) => (i * 131 + 7) % 256));
      for (final extension in ['', '.bin']) {
        expect(() => bookFormat(random, extension), throwsProblem(BookProblem.unknownKind));
        expect(
          () => bookFormat(utf8Bytes(r'{\rtf1\ansi Hello}'), extension),
          throwsProblem(BookProblem.unknownKind),
        );
      }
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
