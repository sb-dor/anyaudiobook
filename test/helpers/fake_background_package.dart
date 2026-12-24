import 'dart:async';
import 'dart:io';

import 'package:background_downloader/background_downloader.dart' as bd;
import 'package:flutter_test/flutter_test.dart';

/// The package as the downloader sees it: the tasks it has, and what a test lets it tell of them.
class FakeBackgroundPackage extends Fake implements bd.FileDownloader {
  FakeBackgroundPackage(this.supportDirectory);

  final String supportDirectory;

  /// Every task it was ever given, in order.
  final List<bd.DownloadTask> asked = <bd.DownloadTask>[];

  /// The tasks on their way.
  final List<bd.DownloadTask> running = <bd.DownloadTask>[];

  int resets = 0;
  Object? configured;

  /// What every call answers with, as when the storage is so full that it cannot even keep its
  /// records.
  Exception? failure;

  /// Whether it takes the tasks it is given.
  bool takes = true;

  final Completer<void> _given = Completer<void>();

  /// Completes with the first tasks.
  Future<void> get given => _given.future;

  /// Holds every answer to new tasks until completed.
  Completer<void>? gate;

  final Map<int, Completer<void>> _waiting = <int, Completer<void>>{};

  /// Waits until [count] tasks are on their way.
  Future<void> has(int count) => running.length == count
      ? Future<void>.value()
      : _waiting.putIfAbsent(count, Completer<void>.new).future;

  late bd.TaskStatusCallback _onStatus;
  late bd.TaskProgressCallback _onProgress;

  /// The names of the files on their way.
  Set<String> get names => <String>{for (final task in running) task.filename};

  bd.DownloadTask task(String name) => running.lastWhere((task) => task.filename == name);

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
    configured = (globalConfig, androidConfig, iOSConfig, desktopConfig);
    return <(String, String)>[];
  }

  @override
  Future<void> resumeFromBackground() async {}

  @override
  Future<List<bool>> enqueueAll(Iterable<bd.Task> tasks) async {
    if (failure case final failure?) throw failure;
    final added = tasks.cast<bd.DownloadTask>().toList();
    asked.addAll(added);
    if (takes) running.addAll(added);
    if (!_given.isCompleted) _given.complete();
    _count();
    await gate?.future;
    return List<bool>.filled(added.length, takes);
  }

  @override
  Future<bool> cancelTasksWithIds(Iterable<String> taskIds) async {
    final ids = taskIds.toSet();
    running.removeWhere((task) => ids.contains(task.taskId));
    return true;
  }

  @override
  Future<int> reset({String group = 'default'}) async {
    if (failure case final failure?) throw failure;
    resets++;
    final count = running.length;
    running.clear();
    _count();
    return count;
  }

  void _count() => _waiting.remove(running.length)?.complete();

  /// Tells the [status] of [task].
  void tell(bd.Task task, bd.TaskStatus status, {bd.TaskException? exception, int? code}) {
    if (status.isFinalState) running.remove(task);
    _onStatus(bd.TaskStatusUpdate(task, status, exception, null, null, code));
  }

  void tellProgress(bd.Task task, double progress) =>
      _onProgress(bd.TaskProgressUpdate(task, progress));

  /// [task] has arrived: the range it asked for of [content], or [content] itself when the server
  /// does not send parts.
  void arrive(bd.DownloadTask task, List<int> content, {bool sendsParts = true}) {
    final [first, last] = RegExp(r'\d+')
        .allMatches(task.headers['Range']!)
        .map((match) => int.parse(match[0]!))
        .toList();
    File('$supportDirectory/${task.directory}/${task.filename}')
      ..createSync(recursive: true)
      ..writeAsBytesSync(sendsParts ? content.sublist(first, last + 1) : content);
    tell(task, bd.TaskStatus.complete, code: sendsParts ? 206 : 200);
  }
}
