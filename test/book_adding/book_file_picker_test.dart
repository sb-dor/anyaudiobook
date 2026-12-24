import 'dart:io';

import 'package:anyaudiobook/book_adding/data/book_file_picker.dart';
import 'package:anyaudiobook/book_adding/models/picked_book.dart';
import 'package:file_selector/file_selector.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late Directory root;
  late Directory copies;

  setUp(() {
    root = Directory.systemTemp.createTempSync('picker');
    copies = Directory('${root.path}/cache')..createSync();
  });

  tearDown(() => root.deleteSync(recursive: true));

  File file(String path) => File('${root.path}/$path')
    ..createSync(recursive: true)
    ..writeAsStringSync('text');

  BookFilePicker picker({bool picksCopies = true, XFile? picked, Exception? failure}) =>
      BookFilePicker(
        picksCopies: picksCopies,
        copyFolder: () async => copies,
        openFile: (groups) async {
          if (failure != null) throw failure;
          return picked;
        },
      );

  test('a picked file comes with its path and its name', () async {
    final book = await picker(picked: XFile('/books/Dune.epub')).pick();

    expect(book?.path, '/books/Dune.epub');
    expect(book?.name, 'Dune.epub');
  });

  test('a closed picker gives nothing', () async {
    expect(await picker().pick(), isNull);
  });

  test('a failure of the picker leaves without the name of the file', () async {
    final pick = picker(failure: Exception('Failed to read file: content://Secret.pdf')).pick();

    await expectLater(
      pick,
      throwsA(isA<BookPickException>().having((e) => '$e', 'text', isNot(contains('Secret')))),
    );
  });

  test('the types offered cover every kind of book, by extension, type id and MIME type', () async {
    var offered = <XTypeGroup>[];
    await BookFilePicker(
      openFile: (groups) async {
        offered = groups;
        return null;
      },
    ).pick();

    final group = offered.single;
    expect(group.extensions, containsAll(<String>['pdf', 'epub', 'fb2', 'zip', 'docx', 'txt']));
    expect(
      group.uniformTypeIdentifiers,
      containsAll(<String>[
        'com.adobe.pdf',
        'org.idpf.epub-container',
        'org.fictionbook.fb2',
        'public.zip-archive',
        'org.openxmlformats.wordprocessingml.document',
        'public.plain-text',
      ]),
    );
    expect(
      group.mimeTypes,
      containsAll(<String>['application/epub+zip', 'application/octet-stream']),
    );
  });

  test('a copy made for the app is removed, with the folder made for it', () async {
    final copy = file('cache/1234/Dune.epub');

    await picker().discard(PickedBook(path: copy.path, name: 'Dune.epub'));

    expect(copy.existsSync(), isFalse);
    expect(copy.parent.existsSync(), isFalse);
    expect(copies.existsSync(), isTrue);
  });

  test('a file outside the folder of copies is never removed', () async {
    final own = file('documents/Dune.epub');

    await picker().discard(PickedBook(path: own.path, name: 'Dune.epub'));
    await picker().discard(
      PickedBook(path: '${copies.path}/../documents/Dune.epub', name: 'Dune.epub'),
    );

    expect(own.existsSync(), isTrue);
  });

  test("where the picker gives the user's own file, nothing is removed", () async {
    final own = file('cache/Dune.epub');

    await picker(picksCopies: false).discard(PickedBook(path: own.path, name: 'Dune.epub'));

    expect(own.existsSync(), isTrue);
  });

  test('a copy that is gone already is no failure', () async {
    await picker().discard(PickedBook(path: '${copies.path}/no/Dune.epub', name: 'Dune.epub'));
  });
}
