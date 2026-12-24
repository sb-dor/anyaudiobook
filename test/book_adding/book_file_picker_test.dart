import 'dart:async';
import 'dart:io';

import 'package:anyaudiobook/book_adding/data/book_file_picker.dart';
import 'package:anyaudiobook/book_adding/models/picked_book.dart';
import 'package:file_selector/file_selector.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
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

  Future<XTypeGroup> offeredOn(TargetPlatform platform) async {
    debugDefaultTargetPlatformOverride = platform;
    addTearDown(() => debugDefaultTargetPlatformOverride = null);
    late XTypeGroup offered;
    await BookFilePicker(
      openFile: (groups) async {
        offered = groups.single;
        return null;
      },
    ).pick();
    debugDefaultTargetPlatformOverride = null;
    return offered;
  }

  test('on iOS any file can be chosen: FB2 is not greyed by another app naming it', () async {
    expect((await offeredOn(TargetPlatform.iOS)).uniformTypeIdentifiers, contains('public.data'));
  });

  test('macOS keeps to the kinds of books, which it also knows by their ending', () async {
    final offered = await offeredOn(TargetPlatform.macOS);

    expect(offered.uniformTypeIdentifiers, isNot(contains('public.data')));
    expect(offered.extensions, contains('fb2'));
  });

  group('the Android picker', () {
    TestWidgetsFlutterBinding.ensureInitialized();
    const channel = MethodChannel('anyaudiobook/book_picker');
    late List<MethodCall> calls;
    Completer<Object?>? gate;
    Object? answer;

    setUp(() {
      debugDefaultTargetPlatformOverride = TargetPlatform.android;
      calls = <MethodCall>[];
      gate = null;
      answer = null;
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger.setMockMethodCallHandler(
        channel,
        (call) async {
          calls.add(call);
          await gate?.future;
          if (answer case final PlatformException error) throw error;
          return answer;
        },
      );
    });

    tearDown(() {
      debugDefaultTargetPlatformOverride = null;
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger.setMockMethodCallHandler(
        channel,
        null,
      );
    });

    test('asks the app itself, with the MIME types, and gives the path and the name', () async {
      answer = <String, Object?>{'path': '/cache/picked/1/Дюна.txt', 'name': 'Дюна.txt'};

      final book = await BookFilePicker().pick();

      expect(book?.path, '/cache/picked/1/Дюна.txt');
      expect(book?.name, 'Дюна.txt');
      expect(calls.single.method, 'pick');
      final arguments = calls.single.arguments as Map<Object?, Object?>;
      expect(arguments['mimeTypes'], containsAll(<String>['application/pdf', 'text/plain']));
    });

    test('a closed picker gives nothing', () async {
      expect(await BookFilePicker().pick(), isNull);
    });

    test('an error keeps its code, and nothing that names the file', () async {
      answer = PlatformException(code: 'no_space', message: 'content://Secret.pdf');

      await expectLater(
        BookFilePicker().pick(),
        throwsA(
          isA<BookPickException>()
              .having((e) => e.errorType, 'type', 'no_space')
              .having((e) => '$e', 'text', isNot(contains('Secret'))),
        ),
      );
    });

    test('a second pick while one is open gives nothing and opens nothing', () async {
      gate = Completer<Object?>();
      answer = <String, Object?>{'path': '/cache/picked/1/a.txt', 'name': 'a.txt'};
      final picker = BookFilePicker();

      final first = picker.pick();
      expect(await picker.pick(), isNull);
      gate!.complete();

      expect((await first)?.name, 'a.txt');
      expect(calls, hasLength(1));
      // Free again afterwards.
      expect((await picker.pick())?.name, 'a.txt');
    });

    /// What the plugin sends back to the app.
    Future<void> fromPlugin(String method, Object? arguments) =>
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger.handlePlatformMessage(
          channel.name,
          channel.codec.encodeMethodCall(MethodCall(method, arguments)),
          (_) {},
        );

    int idOf(MethodCall call) => (call.arguments as Map<Object?, Object?>)['id']! as int;

    test('tells that it copies, the pick it was asked about only', () async {
      gate = Completer<Object?>();
      var told = 0;

      final pick = BookFilePicker().pick(onCopying: () => told++);
      await pumpEventQueue();
      await fromPlugin('copying', idOf(calls.single) - 1);
      expect(told, 0);
      await fromPlugin('copying', idOf(calls.single));
      expect(told, 1);

      gate!.complete();
      await pick;
    });

    test('cancel asks the plugin, and a new pick can start at once', () async {
      final first = gate = Completer<Object?>();
      final picker = BookFilePicker();
      final cancelled = picker.pick();
      await pumpEventQueue();

      gate = null;
      await picker.cancel();
      final second = gate = Completer<Object?>();
      final next = picker.pick();
      await pumpEventQueue();
      expect(calls.map((call) => call.method), ['pick', 'cancel', 'pick']);

      // The answer of the cancelled pick does not free the picker for a third one.
      first.complete();
      expect(await cancelled, isNull);
      expect(await picker.pick(), isNull);
      expect(calls, hasLength(3));
      second.complete();
      await next;
    });

    test('cancel without a pick asks nothing', () async {
      await BookFilePicker().cancel();

      expect(calls, isEmpty);
    });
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
