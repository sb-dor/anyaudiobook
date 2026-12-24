import 'dart:async';

import 'package:background_downloader/background_downloader.dart' as bd;
import 'package:flutter_test/flutter_test.dart';

/// The package as the downloader sees it: what it is asked, and what a test lets it tell.
class FakeBackgroundPackage extends Fake implements bd.FileDownloader {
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

  /// Holds every `enqueue` until completed.
  Completer<void>? enqueueGate;

  final Map<int, Completer<void>> _waiting = <int, Completer<void>>{};

  /// Waits until the package has been asked [count] things in all.
  Future<void> asked(int count) => calls.length >= count
      ? Future<void>.value()
      : _waiting.putIfAbsent(count, Completer<void>.new).future;

  void _call(String name) {
    calls.add(name);
    _waiting.remove(calls.length)?.complete();
  }

  @override
  Future<bool> enqueue(bd.Task task) async {
    _call('enqueue');
    await enqueueGate?.future;
    enqueued.add(task as bd.DownloadTask);
    active.add(task.taskId);
    return true;
  }

  @override
  Future<bool> resume(bd.Task task) async {
    if (!resumable.remove(task.taskId)) return false;
    _call('resume');
    active.add(task.taskId);
    return true;
  }

  @override
  Future<bd.Task?> taskForId(String taskId) async => active.contains(taskId) ? _task(taskId) : null;

  @override
  Future<bool> pause(bd.Task task) async {
    _call('pause');
    if (!pauses || !active.remove(task.taskId)) return false;
    resumable.add(task.taskId);
    if (tellsPauseFirst) tell(bd.TaskStatus.paused, id: task.taskId);
    return true;
  }

  @override
  Future<bool> cancelTaskWithId(String taskId) async {
    _call('cancel');
    active.remove(taskId);
    resumable.remove(taskId);
    return true;
  }

  @override
  Future<int> reset({String group = 'default'}) async {
    _call('reset');
    final count = active.length + resumable.length;
    active.clear();
    resumable.clear();
    return count;
  }

  /// Tells the [status] of the file [id]. The word of a cancel may be late: a file asked for since
  /// stays on its way.
  void tell(bd.TaskStatus status, {bd.TaskException? exception, String id = one}) {
    if (status.isFinalState && status != bd.TaskStatus.canceled) active.remove(id);
    _onStatus(bd.TaskStatusUpdate(_task(id), status, exception));
  }

  void tellProgress(double progress, {String id = one}) =>
      _onProgress(bd.TaskProgressUpdate(_task(id), progress));

  /// The file that is meant where a test names none.
  static const String one = 'voices/one.bin';

  static bd.DownloadTask _task(String id) =>
      bd.DownloadTask(taskId: id, url: 'https://voices.test');
}
