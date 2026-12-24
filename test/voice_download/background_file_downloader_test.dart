import 'dart:io';

import 'package:anyaudiobook/voice_download/data/background_file_downloader.dart';
import 'package:anyaudiobook/voice_download/data/file_downloader.dart';
import 'package:background_downloader/background_downloader.dart' as bd;
import 'package:flutter_test/flutter_test.dart';

/// The package as the downloader sees it: what it is asked, and what a test lets it tell.
class _FakePackage extends Fake implements bd.FileDownloader {
  /// What was asked, in order: `enqueue`, `resume`, `pause`, `cancel`, `reset`.
  final List<String> calls = <String>[];
  final List<bd.DownloadTask> enqueued = <bd.DownloadTask>[];

  /// The tasks it has that run or wait, and those that can go on.
  final Set<String> active = <String>{};
  final Set<String> resumable = <String>{};

  /// Whether the word of a pause comes before the answer to it, as for a file that still queues.
  bool tellsPauseFirst = false;

  /// Whether a pause takes at once; a task that waits for its next try cannot be paused.
  bool pauses = true;

  Object? configured;

  late bd.TaskStatusCallback _onStatus;
  late bd.TaskProgressCallback _onProgress;

  @override
  bd.FileDownloader registerCallbacks({
    String group = 'default',
    bd.TaskStatusCallback? taskStatusCallback,
    bd.TaskProgressCallback? taskProgressCallback,
    bd.TaskNotificationTapCallback? taskNotificationTapCallback,
  }) {
    _onStatus = taskStatusCallback!;
    _onProgress = taskProgressCallback!;
    return this;
  }

  @override
  Future<List<(String, String)>> configure({
    Object? globalConfig,
    Object? androidConfig,
    Object? iOSConfig,
    Object? desktopConfig,
  }) async {
    configured = (globalConfig, iOSConfig);
    return <(String, String)>[];
  }

  @override
  Future<void> resumeFromBackground() async {}

  @override
  Future<bool> enqueue(bd.Task task) async {
    calls.add('enqueue');
    enqueued.add(task as bd.DownloadTask);
    active.add(task.taskId);
    return true;
  }

  @override
  Future<bool> resume(bd.Task task) async {
    if (!resumable.remove(task.taskId)) return false;
    calls.add('resume');
    active.add(task.taskId);
    return true;
  }

  @override
  Future<bd.Task?> taskForId(String taskId) async =>
      active.contains(taskId) ? bd.DownloadTask(taskId: taskId, url: 'https://voices.test') : null;

  @override
  Future<bool> pause(bd.Task task) async {
    calls.add('pause');
    if (!pauses || !active.remove(task.taskId)) return false;
    resumable.add(task.taskId);
    if (tellsPauseFirst) tell(bd.TaskStatus.paused);
    return true;
  }

  @override
  Future<bool> cancelTaskWithId(String taskId) async {
    calls.add('cancel');
    active.remove(taskId);
    resumable.remove(taskId);
    return true;
  }

  @override
  Future<int> reset({String group = 'default'}) async {
    calls.add('reset');
    final count = active.length + resumable.length;
    active.clear();
    resumable.clear();
    return count;
  }

  void tell(bd.TaskStatus status, [bd.TaskException? exception]) {
    if (status.isFinalState) active.remove(_id);
    _onStatus(bd.TaskStatusUpdate(_task, status, exception));
  }

  void tellProgress(double progress) => _onProgress(bd.TaskProgressUpdate(_task, progress));

  static const String _id = 'voices/one.bin';
  static final bd.DownloadTask _task = bd.DownloadTask(taskId: _id, url: 'https://voices.test');
}

void main() {
  late Directory support;
  late _FakePackage package;
  late BackgroundFileDownloader downloader;

  setUp(() {
    support = Directory.systemTemp.createTempSync('file_downloader_test');
    package = _FakePackage();
    downloader = BackgroundFileDownloader(
      supportDirectory: support.path,
      partialFolder: 'voices/partial',
      package: package,
    );
  });

  tearDown(() => support.deleteSync(recursive: true));

  final from = Uri.parse('https://voices.test/one.bin');

  /// Starts the download and gives what it tells: the fractions, an error, and `done`.
  Future<List<Object>> start() async {
    final told = <Object>[];
    downloader
        .download(from, to: 'voices/one.bin')
        .listen(
          (progress) => told.add(progress.fraction),
          onError: told.add,
          onDone: () => told.add('done'),
        );
    await pumpEventQueue();
    return told;
  }

  test(
    'a file is fetched to its place, without anything about the person in the request',
    () async {
      final told = await start();
      final task = package.enqueued.single;
      expect(task.url, '$from');
      expect(task.headers, isEmpty);
      expect(
        (task.baseDirectory, task.directory, task.filename),
        (bd.BaseDirectory.applicationSupport, 'voices', 'one.bin'),
      );
      expect(task.allowPause, isTrue, reason: 'Android stops a long download and goes on with it');
      expect('${package.configured}', contains('${support.path}/voices/partial'));

      package
        ..tell(bd.TaskStatus.running)
        // What the package tells as a run starts, also when it goes on from the middle.
        ..tellProgress(0)
        ..tellProgress(.5)
        ..tellProgress(bd.progressWaitingToRetry)
        ..tellProgress(.7)
        ..tell(bd.TaskStatus.complete);
      await pumpEventQueue();
      expect(told, <Object>[.5, .7, 'done']);
    },
  );

  test('a file on its way from an earlier run of the app is listened to, not fetched', () async {
    package.active.add('voices/one.bin');
    final told = await start();
    expect(package.calls, isEmpty);
    package.tell(bd.TaskStatus.complete);
    await pumpEventQueue();
    expect(told, <Object>['done']);
  });

  test('a file paused in an earlier run goes on', () async {
    package.resumable.add('voices/one.bin');
    await start();
    expect(package.calls, <String>['resume']);
  });

  test('a file that arrived in the meantime is there', () async {
    File('${support.path}/voices/one.bin').createSync(recursive: true);
    expect(await start(), <Object>['done']);
    expect(package.calls, isEmpty);
  });

  test('a pause that did not take is asked for again', () async {
    await start();
    package.pauses = false;
    await downloader.pause();
    package
      ..pauses = true
      ..tell(bd.TaskStatus.running);
    await pumpEventQueue();
    expect(package.calls, <String>['enqueue', 'pause', 'pause']);
    expect(package.resumable, isNotEmpty);
  });

  test('a pause that takes after the resume is undone', () async {
    await start();
    await downloader.pause();
    // The package has not stopped yet, so it has nothing to go on with.
    package.active.addAll(package.resumable);
    package.resumable.clear();
    await downloader.resume();
    expect(package.calls, <String>['enqueue', 'pause']);

    package.active.clear();
    package
      ..resumable.add('voices/one.bin')
      ..tell(bd.TaskStatus.paused);
    await pumpEventQueue();
    expect(package.calls, <String>['enqueue', 'pause', 'resume']);
  });

  // Android ends work in the background after nine minutes; the package goes on by itself a second
  // later. A resume from here would start the file from what an older pause had left.
  Future<void> timeIsUp() async {
    package
      ..active.clear()
      ..resumable.add('voices/one.bin')
      ..tell(bd.TaskStatus.paused);
    await pumpEventQueue();
  }

  test("a pause of the package's own is left to it", () async {
    await start();
    await timeIsUp();
    expect(package.calls, <String>['enqueue']);
  });

  for (final first in <bool>[true, false]) {
    test('so it is after one of the user, told ${first ? 'before' : 'after'} its answer', () async {
      await start();
      package.tellsPauseFirst = first;
      await downloader.pause();
      if (!first) package.tell(bd.TaskStatus.paused);
      await downloader.resume();
      await timeIsUp();
      expect(package.calls, <String>['enqueue', 'pause', 'resume']);
    });
  }

  test('a file that cannot be paused starts again with the resume', () async {
    final told = await start();
    await downloader.pause();
    package
      ..resumable.clear()
      ..tell(bd.TaskStatus.failed, bd.TaskResumeException('cannot resume'));
    await pumpEventQueue();
    expect(told, isEmpty);
    await downloader.resume();
    expect(package.calls, <String>['enqueue', 'pause', 'enqueue']);
  });

  for (final refusal in <bd.TaskException>[
    // The signed address a half-finished file was fetched from is over.
    bd.TaskHttpException('Forbidden', 403),
    bd.TaskResumeException('ETag is not identical'),
  ]) {
    test('a file that cannot go on after ${refusal.exceptionType} starts again, once', () async {
      final told = await start();
      package.tell(bd.TaskStatus.failed, refusal);
      await pumpEventQueue();
      expect(package.calls, <String>['enqueue', 'cancel', 'enqueue']);
      expect(told, isEmpty);

      package.tell(bd.TaskStatus.failed, refusal);
      await pumpEventQueue();
      expect(package.calls, hasLength(3));
      expect(told, <Object>[isA<FileDownloadException>(), 'done']);
    });
  }

  for (final (exception, expected) in <(bd.TaskException, Matcher)>[
    (
      bd.TaskFileSystemException('Insufficient space to store the file to be downloaded'),
      isA<FileDownloadNoSpaceException>(),
    ),
    (
      bd.TaskFileSystemException('write failed: ENOSPC (No space left on device)'),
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
      package.tell(bd.TaskStatus.failed, exception);
      await pumpEventQueue();
      expect(told, <Object>[expected, 'done']);
    });
  }

  test('a cancel ends everything, and a late word of it does not end the next download', () async {
    final told = await start();
    await downloader.cancel();
    await pumpEventQueue();
    expect(told, <Object>['done']);
    expect(package.calls, <String>['enqueue', 'reset']);

    final next = await start();
    package._onStatus(bd.TaskStatusUpdate(_FakePackage._task, bd.TaskStatus.canceled));
    await pumpEventQueue();
    expect(next, isEmpty);
    expect(package.calls, <String>['enqueue', 'reset', 'enqueue']);
  });

  test('to stop listening leaves the file on its way', () async {
    final subscription = downloader.download(from, to: 'voices/one.bin').listen((_) {});
    await pumpEventQueue();
    await subscription.cancel();
    expect(package.calls, <String>['enqueue']);
    package.tellProgress(.5);
  });
}
