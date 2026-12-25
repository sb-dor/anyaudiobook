import 'dart:async';
import 'dart:io';

import 'package:anyaudiobook/voice_download/data/background_file_downloader.dart';
import 'package:anyaudiobook/voice_download/data/file_downloader.dart';
import 'package:background_downloader/background_downloader.dart' as bd;
import 'package:flutter_test/flutter_test.dart';

import '../helpers/fake_background_package.dart';

void main() {
  late Directory support;
  late FakeBackgroundPackage package;
  late BackgroundFileDownloader downloader;

  /// What is free on the disk, in MB.
  late int free;

  final content = List<int>.generate(25, (index) => index);
  final from = Uri.parse('https://voices.test/one.bin');

  /// The downloader of a new run of the app.
  BackgroundFileDownloader open() => BackgroundFileDownloader(
    supportDirectory: support.path,
    folder: 'voices',
    pieceBytes: 10,
    package: package,
    freeSpace: (_) => free * 1024 * 1024,
  );

  setUp(() {
    support = Directory.systemTemp.createTempSync('file_downloader_test');
    package = FakeBackgroundPackage(support.path);
    free = 1000;
    downloader = open();
  });

  tearDown(() => support.deleteSync(recursive: true));

  /// Reads and writes files, so the queue of events alone does not get it to the end.
  Future<void> settle() async {
    for (var i = 0; i < 4; i++) {
      await pumpEventQueue(times: 5);
      await downloader.settled;
    }
  }

  /// Starts the download and gives what it tells: the bytes, an error, and `done`.
  Future<List<Object>> start() async {
    final told = <Object>[];
    downloader
        .download(from, to: 'voices/there/one.bin', bytes: content.length)
        .listen(told.add, onError: told.add, onDone: () => told.add('done'));
    await settle();
    return told;
  }

  Future<void> arrive(String name) async {
    package.arrive(package.task(name), content);
    await settle();
  }

  File place() => File('${support.path}/voices/there/one.bin');

  test('a file is asked for in pieces, all at once, with nothing about the person', () async {
    await start();
    expect(package.names, <String>{'one.bin.0', 'one.bin.1', 'one.bin.2'});
    expect(package.running.map((task) => task.headers), <Map<String, String>>[
      <String, String>{'Range': 'bytes=0-9'},
      <String, String>{'Range': 'bytes=10-19'},
      <String, String>{'Range': 'bytes=20-24'},
    ]);
    for (final task in package.running) {
      expect(task.url, '$from');
      expect(
        (task.baseDirectory, task.directory),
        (bd.BaseDirectory.applicationSupport, 'voices/pieces'),
      );
    }
    expect('${package.configured}', contains('${support.path}/voices/partial'));
  });

  test('the count adds up over the pieces, and the file is put together', () async {
    final told = await start();
    package
      ..tell(package.task('one.bin.1'), bd.TaskStatus.running)
      // What the package tells as a run starts, and of one that waits.
      ..tellProgress(package.task('one.bin.1'), 0)
      ..tellProgress(package.task('one.bin.1'), .5)
      ..tellProgress(package.task('one.bin.1'), bd.progressWaitingToRetry)
      ..tellProgress(package.task('one.bin.0'), .2);
    await arrive('one.bin.2');
    await arrive('one.bin.1');
    expect(place().existsSync(), isFalse);
    await arrive('one.bin.0');

    expect(told, <Object>[0, 5, 7, 12, 17, 25, 'done']);
    expect(place().readAsBytesSync(), content);
    expect(Directory('${support.path}/voices/pieces').listSync(), isEmpty);
  });

  // Whatever ended the last run, and whatever the records of the package say of it: swiped away on
  // iOS they still run (F1), after a full storage they wait for a try that never comes (F2).
  test('a new run of the app asks for what is not here, whatever the package has', () async {
    await start();
    await arrive('one.bin.1');
    File('${support.path}/voices/partial/com.bbflight.background_downloader1')
      ..createSync(recursive: true)
      ..writeAsBytesSync(<int>[1, 2, 3]);
    final left = package.running.toList();

    downloader = open();
    final told = await start();
    expect(package.names, <String>{'one.bin.0', 'one.bin.2'});
    expect(package.running, isNot(contains(isIn(left))), reason: 'the old ones are given up');
    expect(told, <Object>[10]);
    expect(
      Directory('${support.path}/voices/partial').existsSync(),
      isFalse,
      reason: 'also what the first version of the download had left there',
    );
  });

  test('pieces that arrived while the app was closed are put together at the start', () async {
    await start();
    for (final task in package.running.toList()) {
      final (first, last) = switch (task.filename) {
        'one.bin.0' => (0, 10),
        'one.bin.1' => (10, 20),
        _ => (20, 25),
      };
      File('${support.path}/voices/pieces/${task.filename}')
        ..createSync(recursive: true)
        ..writeAsBytesSync(content.sublist(first, last));
    }
    package.asked.clear();

    downloader = open();
    expect(await start(), <Object>[25, 'done']);
    expect(package.asked, isEmpty);
    expect(place().readAsBytesSync(), content);
  });

  test('a stop gives up the pieces on their way, and the next download asks for them', () async {
    final told = await start();
    await arrive('one.bin.0');
    final late = package.task('one.bin.1');
    await downloader.stop();
    expect(package.running, isEmpty);
    expect(told, <Object>[0, 10, 'done']);

    final next = await start();
    expect(package.names, <String>{'one.bin.1', 'one.bin.2'});
    // Late words of the pieces given up.
    package
      ..tell(late, bd.TaskStatus.canceled)
      ..tell(late, bd.TaskStatus.failed, exception: bd.TaskConnectionException('gone'));
    await settle();
    expect(next, <Object>[10]);
    expect(package.names, <String>{'one.bin.1', 'one.bin.2'});
  });

  test('a stop while the package takes the pieces leaves none on their way', () async {
    package.gate = Completer<void>();
    downloader.download(from, to: 'voices/there/one.bin', bytes: content.length).listen((_) {});
    await package.given;
    final stopped = downloader.stop();
    package.gate!.complete();
    await stopped;
    expect(package.running, isEmpty);
  });

  test('a stop as the first thing gives up what an earlier run left', () async {
    await start();
    downloader = open();
    await downloader.stop();
    expect(package.running, isEmpty);
  });

  for (final status in <bd.TaskStatus>[bd.TaskStatus.canceled, bd.TaskStatus.paused]) {
    test('a piece that is ${status.name} by the system is asked for again', () async {
      final told = await start();
      package.tell(package.task('one.bin.1'), status);
      await settle();
      expect(package.asked.map((task) => task.filename).last, 'one.bin.1');
      expect(package.asked, hasLength(4));
      expect(told, <Object>[0]);
    });
  }

  test('a server that does not send parts is asked once for the whole file', () async {
    final told = await start();
    package.arrive(package.task('one.bin.1'), content, sendsParts: false);
    await settle();
    expect(told, <Object>[0, 25, 'done']);
    expect(package.running, isEmpty);
    expect(place().readAsBytesSync(), content);
  });

  test('a piece of the wrong length is a refusal', () async {
    final told = await start();
    package.arrive(package.task('one.bin.1'), <int>[1, 2, 3], sendsParts: false);
    await settle();
    expect(told, <Object>[
      0,
      isA<FileDownloadRefusedException>().having((error) => error.statusCode, 'status', 200),
      'done',
    ]);
  });

  test('a storage that is full as a piece waits for its next try ends the download', () async {
    final told = await start();
    package.tell(package.task('one.bin.1'), bd.TaskStatus.waitingToRetry);
    await settle();
    expect(told, <Object>[0], reason: 'there is room: the package tries again');

    // Enough for the piece, but not with what has to stay free.
    free = 25;
    package.tell(package.task('one.bin.1'), bd.TaskStatus.waitingToRetry);
    await settle();
    expect(told, <Object>[0, isA<FileDownloadNoSpaceException>(), 'done']);
  });

  test('a package that failed once is asked again by the next download', () async {
    package.failure = const FileSystemException('database or disk is full');
    expect(await start(), <Object>[isA<FileSystemException>(), 'done']);
    package.failure = null;
    expect(await start(), <Object>[0]);
    expect(package.names, hasLength(3));
  });

  test('pieces the system does not take are an error', () async {
    package.takes = false;
    expect(await start(), <Object>[0, isA<StateError>(), 'done']);
  });

  for (final (exception, expected) in <(bd.TaskException, Matcher)>[
    (
      bd.TaskFileSystemException('Insufficient space to store the file to be downloaded'),
      isA<FileDownloadNoSpaceException>(),
    ),
    (bd.TaskConnectionException('timeout'), isA<FileDownloadConnectionException>()),
    // Android calls every error of input and output one of the file system.
    (bd.TaskFileSystemException('UnknownHostException'), isA<FileDownloadConnectionException>()),
    (
      bd.TaskHttpException('Server error', 503),
      isA<FileDownloadRefusedException>().having((error) => error.statusCode, 'status', 503),
    ),
  ]) {
    test('${exception.exceptionType} "${exception.description}" is told as it is', () async {
      final told = await start();
      package.tell(package.running.first, bd.TaskStatus.failed, exception: exception);
      await settle();
      expect(told, <Object>[0, expected, 'done']);
    });
  }

  test('without an answer of the system there is room', () {
    downloader = BackgroundFileDownloader(
      supportDirectory: support.path,
      folder: 'voices',
      package: package,
      freeSpace: (_) => null,
    );
    expect(downloader.hasRoom, isTrue);
  });

  test('to stop listening leaves the file on its way', () async {
    final subscription = downloader
        .download(from, to: 'voices/there/one.bin', bytes: content.length)
        .listen((_) {});
    await settle();
    await subscription.cancel();
    expect(package.running, hasLength(3));
    package.tellProgress(package.task('one.bin.1'), .5);
  });
}
