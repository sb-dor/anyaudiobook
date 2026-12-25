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

  /// The tasks it has a record of though nobody works on them.
  final List<bd.DownloadTask> records = <bd.DownloadTask>[];

  /// What iOS has to say of tasks since the app was closed: that they have arrived, with the content,
  /// or that they were cancelled. It says so once the app opens its session, and the package takes it
  /// only of tasks it has a record of.
  final List<(bd.DownloadTask, List<int>?)> _untold = <(bd.DownloadTask, List<int>?)>[];

  /// Whether iOS says it before the package answers the call that opens the session, or after.
  bool tellsAtOnce = true;

  int resets = 0;

  /// How often it was asked for its tasks.
  int looks = 0;
  Object? configured;

  /// How many tasks iOS may have at once, each time that was said.
  final List<int?> limits = <int?>[];

  /// What every call answers with, as when the storage is so full that it cannot even keep its
  /// records.
  Exception? failure;

  /// Whether it takes the tasks it is given.
  bool takes = true;

  /// Whether it can write a record of what it takes. It says "taken" all the same.
  bool keepsRecords = true;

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
    if (globalConfig != null) {
      configured = (globalConfig, androidConfig, iOSConfig, desktopConfig);
    }
    for (final item in iOSConfig is List<Object?> ? iOSConfig : <Object?>[iOSConfig]) {
      if (item case (bd.Config.holdingQueue, (final int? limit, null, null))) limits.add(limit);
    }
    return <(String, String)>[];
  }

  @override
  Future<void> resumeFromBackground() async {}

  @override
  Future<List<bool>> enqueueAll(Iterable<bd.Task> tasks) async {
    if (failure case final failure?) throw failure;
    final added = tasks.cast<bd.DownloadTask>().toList();
    asked.addAll(added);
    if (takes && keepsRecords) running.addAll(added);
    if (!_given.isCompleted) _given.complete();
    _count();
    await gate?.future;
    return List<bool>.filled(added.length, takes);
  }

  @override
  Future<List<bd.Task>> allTasks({
    String group = 'default',
    bool includeTasksWaitingToRetry = true,
    bool allGroups = false,
  }) async {
    looks++;
    if (failure case final failure?) throw failure;
    final all = <bd.Task>[...running, ...records, for (final (task, _) in _untold) task];
    if (tellsAtOnce) {
      _tellUntold();
    } else {
      Timer.run(_tellUntold);
    }
    return all;
  }

  void _tellUntold() {
    final untold = _untold.toList();
    _untold.clear();
    for (final (task, content) in untold) {
      if (content == null) {
        tell(task, bd.TaskStatus.canceled);
      } else {
        arrive(task, content);
      }
    }
  }

  /// [task] arrives while the app is closed on iOS.
  void arriveUnseen(bd.DownloadTask task, List<int> content) {
    running.remove(task);
    _untold.add((task, content));
  }

  /// The user swipes the app away on iOS: it cancels every task.
  void swipeAway() {
    _untold.addAll(running.map((task) => (task, null)));
    running.clear();
  }

  /// [task] is gone without a word.
  void lose(bd.DownloadTask task) => running.remove(task);

  @override
  Future<bool> cancelTasksWithIds(Iterable<String> taskIds) async {
    final ids = taskIds.toSet();
    running.removeWhere((task) => ids.contains(task.taskId));
    records.removeWhere((task) => ids.contains(task.taskId));
    return true;
  }

  @override
  Future<int> reset({String group = 'default'}) async {
    if (failure case final failure?) throw failure;
    resets++;
    final count = running.length;
    running.clear();
    records.clear();
    // The session opens after that: nothing takes what it tells.
    _untold.clear();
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
