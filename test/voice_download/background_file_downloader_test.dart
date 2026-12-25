import 'dart:async';
import 'dart:io';

import 'package:anyaudiobook/voice_download/data/background_file_downloader.dart';
import 'package:anyaudiobook/voice_download/data/file_downloader.dart';
import 'package:background_downloader/background_downloader.dart' as bd;
import 'package:fake_async/fake_async.dart';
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
  BackgroundFileDownloader open({bool onIos = false}) => BackgroundFileDownloader(
    isIos: onIos,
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

  // A server that speaks HTTP/2 sends whatever iOS is given at once: every piece would be half here
  // when the download is paused. And iOS wakes the app ever more rarely to ask for the next ones, so
  // it needs all of them when the app goes.
  test(
    'iOS gets a few pieces at a time while the app is in front, and all when it leaves',
    () async {
      downloader = open(onIos: true)..handOver();
      expect(package.limits, isEmpty, reason: 'nothing is on its way');
      await start();
      expect(package.limits, <int?>[6]);
      downloader.handOver();
      await settle();
      expect(package.limits, <int?>[6, null]);
      downloader.lookAgain();
      await settle();
      expect(package.limits, <int?>[6, null, 6]);
    },
  );

  test('iOS gets all when the app leaves at the first moment, until the next start', () async {
    downloader = open(onIos: true);
    final started = start();
    downloader.handOver();
    await started;
    expect(package.limits.last, isNull);
    await downloader.stop();
    await start();
    expect(package.limits.last, 6);
  });

  test('Android keeps to its own few, whether the app is in front or not', () async {
    await start();
    downloader
      ..handOver()
      ..lookAgain();
    await settle();
    expect(package.limits, <int?>[6]);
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

  test('pieces Android put in their place while the app was closed are kept', () async {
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

  // iOS hands over what arrived only when the app opens its session, and the package takes only
  // what it still has a record of.
  for (final tellsAtOnce in <bool>[true, false]) {
    group('on iOS, told ${tellsAtOnce ? 'before' : 'after'} the list of tasks,', () {
      setUp(() {
        package.tellsAtOnce = tellsAtOnce;
        downloader = open(onIos: true);
      });

      /// The app starts again.
      Future<List<Object>> startAgain() async {
        package.asked.clear();
        downloader = open(onIos: true);
        return start();
      }

      test('what arrived while the app was closed is kept, and the rest goes on', () async {
        await start();
        await arrive('one.bin.0');
        package.arriveUnseen(package.task('one.bin.1'), content);

        final told = await startAgain();
        expect(package.asked, isEmpty);
        expect(package.names, <String>{'one.bin.2'});
        await arrive('one.bin.2');
        expect(told.last, 'done');
        expect(place().readAsBytesSync(), content);
      });

      test('everything arrived while the app was closed', () async {
        await start();
        for (final task in package.running.toList()) {
          package.arriveUnseen(task, content);
        }
        expect((await startAgain()).last, 'done');
        expect(package.asked, isEmpty);
        expect(place().readAsBytesSync(), content);
      });

      // F1.
      test('what a swipe cancelled is asked for anew', () async {
        await start();
        await arrive('one.bin.0');
        package.swipeAway();

        await startAgain();
        expect(package.names, <String>{'one.bin.1', 'one.bin.2'});
        expect(package.asked, hasLength(2));
      });

      test('tasks of other pieces are given up', () async {
        await start();
        package.asked.clear();
        downloader = BackgroundFileDownloader(
          isIos: true,
          supportDirectory: support.path,
          folder: 'voices',
          pieceBytes: 15,
          package: package,
        );
        await start();
        expect(package.running, package.asked);
        expect(package.asked.map((task) => task.headers['Range']), <String>[
          'bytes=0-14',
          'bytes=15-24',
        ]);
      });

      test('a stop gives them up', () async {
        await start();
        downloader = open(onIos: true);
        await downloader.stop();
        expect(package.running, isEmpty);
      });
    });
  }

  // The package loses pieces without a word when it cannot write its records.
  group('without a word', () {
    late FakeAsync time;

    setUp(() => time = FakeAsync());

    /// Lets [duration] pass. The time is fake but the disk is not, and answers in its own.
    Future<void> pass(Duration duration) async {
      time.elapse(duration);
      for (var i = 0; i < 3; i++) {
        var isSettled = false;
        time.run((_) => unawaited(downloader.settled.then((_) => isSettled = true)));
        while (!isSettled) {
          time.elapse(Duration.zero);
          await Future<void>.delayed(Duration.zero);
        }
      }
    }

    Future<List<Object>> startIn(BackgroundFileDownloader opened) async {
      downloader = opened;
      final told = <Object>[];
      time.run(
        (_) => downloader
            .download(from, to: 'voices/there/one.bin', bytes: content.length)
            .listen(told.add, onError: told.add, onDone: () => told.add('done')),
      );
      await pass(Duration.zero);
      return told;
    }

    /// Runs [body] as a word of the package.
    Future<void> tell(void Function() body) async {
      time.run((_) => body());
      await pass(Duration.zero);
    }

    test('of a piece that is gone, it is asked for anew', () async {
      final told = await startIn(open());
      await tell(() => package.arrive(package.task('one.bin.0'), content));
      await tell(() => package.arrive(package.task('one.bin.1'), content));
      package
        ..lose(package.task('one.bin.2'))
        ..asked.clear();

      await pass(const Duration(seconds: 29));
      expect(package.asked, isEmpty);
      await pass(const Duration(seconds: 1));
      expect(package.names, <String>{'one.bin.2'});
      expect(package.asked, hasLength(1));
      await tell(() => package.arrive(package.task('one.bin.2'), content));
      expect(told, <Object>[0, 10, 20, 25, 'done']);
    });

    test('of a piece that is gone but stands on the disk, it is taken', () async {
      final told = await startIn(open());
      final task = package.task('one.bin.0');
      File('${support.path}/voices/pieces/one.bin.0')
        ..createSync(recursive: true)
        ..writeAsBytesSync(content.sublist(0, 10));
      package
        ..lose(task)
        ..asked.clear();
      await pass(const Duration(seconds: 30));
      expect(told, <Object>[0, 10]);
      expect(package.asked, isEmpty);

      // The word comes after all.
      await tell(() => package.tell(task, bd.TaskStatus.complete, code: 206));
      expect(told, <Object>[0, 10]);
    });

    // iOS: the package has moved the file, but could not delete its record.
    test('of a piece that stands on the disk, a record does not hide it', () async {
      final told = await startIn(open());
      final task = package.task('one.bin.0');
      File('${support.path}/voices/pieces/one.bin.0')
        ..createSync(recursive: true)
        ..writeAsBytesSync(content.sublist(0, 10));
      package
        ..lose(task)
        ..records.add(task)
        ..asked.clear();
      await pass(const Duration(seconds: 30));
      expect(told, <Object>[0, 10]);
      expect(package.asked, isEmpty);
      expect(package.records, isEmpty);
    });

    test('of pieces that wait for a network, nothing happens', () async {
      final told = await startIn(open());
      package.asked.clear();
      for (var minute = 0; minute < 20; minute++) {
        await pass(const Duration(minutes: 1));
      }
      expect(package.asked, isEmpty);
      expect(package.running, hasLength(3));
      expect(told, <Object>[0]);
    });

    test('the package is not even asked while a slow connection brings something', () async {
      await startIn(open());
      final looks = package.looks;
      for (var i = 1; i < 20; i++) {
        await pass(const Duration(seconds: 20));
        await tell(() => package.tellProgress(package.task('one.bin.1'), i / 20));
      }
      expect(package.looks, looks);
    });

    test('of a download that is stopped, nothing happens', () async {
      await startIn(open());
      await tell(() => unawaited(downloader.stop()));
      final looks = package.looks;
      package.asked.clear();
      await pass(const Duration(minutes: 20));
      expect(package.looks, looks);
      expect(package.asked, isEmpty);
    });

    test('of a piece that is gone, the app coming back asks at once', () async {
      await startIn(open());
      package
        ..lose(package.task('one.bin.1'))
        ..asked.clear();
      await tell(downloader.lookAgain);
      expect(package.asked.single.filename, 'one.bin.1');
    });

    test('a package that cannot answer is asked again later', () async {
      final told = await startIn(open());
      package
        ..lose(package.task('one.bin.1'))
        ..asked.clear()
        ..failure = const FileSystemException('database is locked');
      await pass(const Duration(seconds: 30));
      expect(told, <Object>[0]);
      package.failure = null;
      await pass(const Duration(seconds: 30));
      expect(package.asked.single.filename, 'one.bin.1');
    });

    /// The app starts again on iOS, with the three tasks it had left there.
    Future<List<Object>> startAgain() {
      package.asked.clear();
      time = FakeAsync();
      return startIn(open(onIos: true));
    }

    // Killed between the record and the work: iOS has no word for such a task, ever.
    test(
      'of tasks with nothing behind them, one is replaced, and the rest once it is here',
      () async {
        await startIn(open(onIos: true));
        package
          ..records.addAll(package.running)
          ..running.clear();
        final told = await startAgain();

        await pass(const Duration(seconds: 29));
        expect(package.asked, isEmpty);
        await pass(const Duration(seconds: 1));
        expect(package.asked, hasLength(1));
        expect(package.records, hasLength(2));

        final first = package.asked.single;
        await tell(() => package.arrive(first, content));
        await pass(const Duration(seconds: 29));
        expect(package.asked, hasLength(1));
        await pass(const Duration(seconds: 1));
        expect(package.asked, hasLength(3));
        expect(package.records, isEmpty);
        for (final task in package.running.toList()) {
          await tell(() => package.arrive(task, content));
        }
        expect(told.last, 'done');
        expect(place().readAsBytesSync(), content);
      },
    );

    // iOS is as silent without a network, and has pieces that are half here.
    test('of tasks that wait for a network, no more than one is replaced', () async {
      await startIn(open(onIos: true));
      final waiting = package.running.toList();
      final told = await startAgain();
      for (var minute = 0; minute < 10; minute++) {
        await pass(const Duration(minutes: 1));
      }
      expect(package.asked, hasLength(1));
      expect(package.running.toSet().intersection(waiting.toSet()), hasLength(2));

      // The network is back.
      for (final task in package.running.toList()) {
        await tell(() => package.tellProgress(task, .5));
      }
      for (final task in package.running.toList()) {
        await tell(() => package.arrive(task, content));
      }
      expect(package.asked, hasLength(1));
      expect(told.last, 'done');
    });

    test('of the others after one has said something, no more than one is replaced', () async {
      await startIn(open(onIos: true));
      await startAgain();
      await tell(() => package.tellProgress(package.task('one.bin.0'), .5));
      for (var minute = 0; minute < 10; minute++) {
        await pass(const Duration(minutes: 1));
      }
      expect(package.asked, hasLength(1));
      expect(package.asked.single.filename, isNot('one.bin.0'));
    });

    // The package says so by itself, and iOS of a try that failed.
    test('that the replaced one is asked for or tried again proves no network', () async {
      await startIn(open(onIos: true));
      await startAgain();
      await pass(const Duration(seconds: 30));
      final first = package.asked.single;
      for (final status in <bd.TaskStatus>[
        bd.TaskStatus.enqueued,
        bd.TaskStatus.running,
        bd.TaskStatus.waitingToRetry,
      ]) {
        await tell(() => package.tell(first, status));
        await pass(const Duration(minutes: 1));
      }
      expect(package.asked, hasLength(1));
    });

    test('tasks of an earlier run that nobody wants are given up, and only those', () async {
      await startIn(open(onIos: true));
      final wanted = package.running.toList();
      final others = <bd.DownloadTask>[
        for (final name in <String>['one.bin', 'other.bin.0'])
          bd.DownloadTask(url: 'https://voices.test/$name', filename: name),
      ];
      package.running.addAll(others);
      await startAgain();
      // The connection is a good one: there is no silence.
      for (var i = 1; i < 5; i++) {
        await pass(const Duration(seconds: 10));
        await tell(() => package.tellProgress(wanted.first, i / 5));
      }
      expect(package.running, wanted);
    });

    // As on a disk with no byte left.
    for (final onIos in <bool>[true, false]) {
      test('a piece that is lost twice in a row ends the download, on iOS: $onIos', () async {
        package.keepsRecords = false;
        final told = await startIn(open(onIos: onIos));
        await pass(const Duration(seconds: 30));
        expect(told, <Object>[0]);
        await pass(const Duration(seconds: 30));
        expect(told, <Object>[
          0,
          if (onIos) isA<FileDownloadNoSpaceException>() else isA<StateError>(),
          'done',
        ]);
      });
    }

    // It was dead, not lost: the package had its record.
    test('a piece that was replaced as dead and then lost once is asked for again', () async {
      await startIn(open(onIos: true));
      package
        ..records.addAll(package.running)
        ..running.clear();
      final told = await startAgain();
      await pass(const Duration(seconds: 30));
      final trial = package.asked.single;
      package.lose(trial);
      await pass(const Duration(seconds: 30));

      expect(told, <Object>[0]);
      expect(package.asked.map((task) => task.filename), <String>[trial.filename, trial.filename]);

      // A disk with no byte left still ends it.
      package.lose(package.task(trial.filename));
      await pass(const Duration(seconds: 30));
      expect(told, <Object>[0, isA<FileDownloadNoSpaceException>(), 'done']);
    });

    // The app comes back to the front, and looks before that word is here.
    test('a piece whose failure is told late, twice in a row: that is not a full disk', () async {
      final told = await startIn(open(onIos: true));
      for (var i = 0; i < 2; i++) {
        final task = package.task('one.bin.1');
        package.lose(task);
        await tell(downloader.lookAgain);
        await tell(
          () => package.tell(
            task,
            bd.TaskStatus.failed,
            exception: bd.TaskConnectionException('gone'),
          ),
        );
      }
      expect(told, <Object>[0]);
      expect(package.names, <String>{'one.bin.0', 'one.bin.1', 'one.bin.2'});

      // The next one is heard in time.
      await tell(
        () => package.tell(
          package.task('one.bin.1'),
          bd.TaskStatus.failed,
          exception: bd.TaskConnectionException('gone'),
        ),
      );
      expect(told, <Object>[0, isA<FileDownloadConnectionException>(), 'done']);
    });

    // The package says "enqueued" also of a piece it could write no record of.
    test('that a lost piece was enqueued, told late, does not hide a full disk', () async {
      final told = await startIn(open(onIos: true));
      final task = package.task('one.bin.1');
      package.lose(task);
      await tell(downloader.lookAgain);
      await tell(() => package.tell(task, bd.TaskStatus.enqueued));
      package.lose(package.task('one.bin.1'));
      await tell(downloader.lookAgain);
      expect(told, <Object>[0, isA<FileDownloadNoSpaceException>(), 'done']);
    });

    test('the replaced one comes with the whole file: the rest is replaced all the same', () async {
      /// Both files, in a new run of the app.
      Future<void> startBoth() async {
        await startIn(open(onIos: true));
        time.run(
          (_) => downloader
              .download(
                Uri.parse('https://voices.test/two.bin'),
                to: 'voices/there/two.bin',
                bytes: 10,
              )
              .listen((_) {}),
        );
        await pass(Duration.zero);
      }

      await startBoth();
      package
        ..records.addAll(package.running)
        ..running.clear()
        ..asked.clear();
      time = FakeAsync();
      await startBoth();
      await pass(const Duration(seconds: 30));
      expect(package.asked.single.filename, 'one.bin.0');

      // This one was alive.
      final other = package.records.firstWhere((task) => task.filename == 'one.bin.1');
      package
        ..records.remove(other)
        ..running.add(other);
      await tell(() => package.arrive(other, content, sendsParts: false));
      expect(place().existsSync(), isTrue);
      expect(package.records.map((task) => task.filename), <String>['two.bin.0']);
      await pass(const Duration(seconds: 30));
      expect(package.records, isEmpty, reason: 'the whole file proved that there is a network');
      expect(package.names, <String>{'two.bin.0'});
    });

    // The package has put the piece in its place but could not write that down.
    test('of a task of an earlier run whose piece is here, it is given up', () async {
      await startIn(open(onIos: true));
      final done = package.task('one.bin.0');
      await tell(() => package.arrive(done, content));
      package
        ..records.add(done)
        ..asked.clear();
      time = FakeAsync();

      final told = await startIn(open(onIos: true));
      expect(package.records, isEmpty);
      await tell(() => package.arrive(package.task('one.bin.1'), content));
      await tell(() => package.arrive(package.task('one.bin.2'), content));
      expect(package.asked, isEmpty);
      expect(told, <Object>[10, 20, 25, 'done']);
    });

    test('of a task of an earlier run while the app slept, it is kept', () async {
      await startIn(open(onIos: true));
      package.asked.clear();
      time = FakeAsync();
      await startIn(open(onIos: true));
      time.elapseBlocking(const Duration(minutes: 10));
      await pass(Duration.zero);
      expect(package.asked, isEmpty);
    });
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

  test('of a server that does not send parts nothing else is left', () async {
    await start();
    await arrive('one.bin.0');
    await arrive('one.bin.2');
    package.arrive(package.task('one.bin.1'), content, sendsParts: false);
    await settle();
    expect(place().readAsBytesSync(), content);
    expect(Directory('${support.path}/voices/pieces').listSync(), isEmpty);
  });

  test('a leftover that cannot be deleted yet is no error', () async {
    final leftovers = Directory('${support.path}/voices/partial')..createSync(recursive: true);
    File('${leftovers.path}/one').writeAsBytesSync(<int>[1]);
    Process.runSync('chmod', <String>['500', leftovers.path]);
    addTearDown(() => Process.runSync('chmod', <String>['700', leftovers.path]));
    expect(await start(), <Object>[0]);
    await downloader.stop();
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
