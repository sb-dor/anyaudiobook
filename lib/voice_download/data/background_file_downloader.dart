import 'dart:async';
import 'dart:io';

import 'package:anyaudiobook/voice_download/data/file_downloader.dart';
import 'package:background_downloader/background_downloader.dart' as bd;

/// The tasks of this downloader within the package.
const String _group = 'files';

/// Room that has to stay free on the device after a file has arrived, in MB.
const int _spareSpace = 20;

/// How a lost connection is tried again: after 2, 4, 8, 16 and 30 seconds, and from the start of
/// that row whenever something has arrived. Android and iOS wait for a connection by themselves
/// first, so there the row runs only while there is one.
const int _retries = 5;
const bd.RetryConfig _retryConfig = bd.RetryConfig(
  maxRetryDelay: Duration(seconds: 30),
  maxTotalRetries: 100,
);

/// [IFileDownloader] over `background_downloader`: Android's WorkManager, a background session on
/// iOS, isolates of the app on the desktop.
///
/// The package does what it is asked a little later, or not at all when a file is in the wrong
/// state for it (one that waits for its next try cannot be paused). So a tap only sets what is
/// wanted, and every file is brought there again with each thing the package tells of it.
final class BackgroundFileDownloader implements IFileDownloader {
  /// [partialFolder] is where files stand while they arrive, below [supportDirectory], on the
  /// systems that let the app choose (not on iOS). [package] is for tests.
  BackgroundFileDownloader({
    required this._supportDirectory,
    required this._partialFolder,
    this._package,
  });

  final String _supportDirectory;
  final String _partialFolder;
  final bd.FileDownloader? _package;

  /// Opened with the first download: most starts of the app need none.
  late final bd.FileDownloader _downloads = _package ?? bd.FileDownloader();

  late final Future<void> _ready = _prepare();

  /// The files on their way, by the id of their task, whether or not anyone listens: a file nobody
  /// listens to must still be held or stopped with the others.
  final Map<String, _Arrival> _arrivals = <String, _Arrival>{};

  /// Whether the files are to be held.
  bool _held = false;

  Future<void> _prepare() async {
    _downloads.registerCallbacks(
      group: _group,
      taskStatusCallback: _onStatus,
      taskProgressCallback: _onProgress,
    );
    await _downloads.configure(
      globalConfig: <(String, Object)>[
        // Ours to clean, on the disk of the finished file, and out of the backups with it. The
        // cache folder would be the system's to empty during a long pause.
        (bd.Config.tempFilePath, '$_supportDirectory/$_partialFolder'),
        (bd.Config.checkAvailableSpace, _spareSpace),
      ],
      iOSConfig: (bd.Config.excludeFromCloudBackup, bd.Config.always),
    );
    // What the system told while the app was closed.
    await _downloads.resumeFromBackground();
  }

  @override
  Stream<FileProgress> download(Uri from, {required String to}) {
    // Closed in _end and in cancel, or left by who listened.
    // ignore: close_sinks
    final listener = StreamController<FileProgress>();
    listener
      ..onListen = () {
        final arrival = (_arrivals[to] ??= _Arrival(_taskOf(from, to)))..listener = listener;
        unawaited(_settle(arrival));
      }
      ..onCancel = () {
        final arrival = _arrivals[to];
        if (arrival?.listener == listener) arrival?.listener = null;
      };
    return listener.stream;
  }

  bd.DownloadTask _taskOf(Uri from, String to) {
    final slash = to.lastIndexOf('/');
    return bd.DownloadTask(
      // The same after a restart of the app, so that the file is found again.
      taskId: to,
      url: '$from',
      filename: to.substring(slash + 1),
      directory: slash < 0 ? '' : to.substring(0, slash),
      // Never the full path: iOS moves the folder of the app with an update.
      baseDirectory: bd.BaseDirectory.applicationSupport,
      group: _group,
      updates: bd.Updates.statusAndProgress,
      retries: _retries,
      // Also what lets Android's nine minutes for work in the background pass: the package
      // pauses the file and goes on with it in new work. (Android 17 also gave an app behind
      // others only 20 minutes of work an hour; the rest arrives once the app is opened.)
      allowPause: true,
      options: bd.TaskOptions(retryConfig: _retryConfig),
    );
  }

  @override
  Future<void> pause() {
    _held = true;
    return _settleAll();
  }

  @override
  Future<void> resume() {
    _held = false;
    return _settleAll();
  }

  @override
  Future<void> cancel() async {
    final arrivals = _arrivals.values.toList();
    _arrivals.clear();
    await _ready;
    await Future.wait(<Future<void>>[for (final arrival in arrivals) arrival.turn]);
    await _downloads.reset(group: _group);
    for (final arrival in arrivals) {
      unawaited(arrival.listener?.close());
    }
  }

  Future<void> _settleAll() =>
      Future.wait(<Future<void>>[for (final arrival in _arrivals.values) _settle(arrival)]);

  /// Brings the file where it is wanted, held or on its way, once what was asked for it before is
  /// done.
  Future<void> _settle(_Arrival arrival) => arrival.turn = arrival.turn.then((_) async {
    try {
      await _ready;
      if (!_isWanted(arrival)) return;
      if (_held) {
        // Before the answer: the word of the pause may overtake it.
        arrival.pauseAsked = true;
        if (!await _downloads.pause(arrival.task)) arrival.pauseAsked = false;
      } else {
        await _goOn(arrival);
      }
    } on Object catch (error, stackTrace) {
      _end(arrival, error, stackTrace);
    }
  });

  Future<void> _goOn(_Arrival arrival) async {
    final task = arrival.task;
    // Paused, or failed with a part of it here: in this run of the app or an earlier one.
    if (await _downloads.resume(task)) return;
    if (await _downloads.taskForId(task.taskId) != null) return;
    // It may have arrived between the look of the caller and the start of the listening.
    if (File('$_supportDirectory/${task.taskId}').existsSync()) return _end(arrival);
    if (!_isWanted(arrival)) return;
    if (!await _downloads.enqueue(task)) _end(arrival, const FileDownloadConnectionException());
  }

  bool _isWanted(_Arrival arrival) => _arrivals[arrival.task.taskId] == arrival;

  void _onProgress(bd.TaskProgressUpdate update) {
    // Below 0 stands for a status. 0 is told as every run starts, also one that goes on from the
    // middle.
    if (update.progress <= 0 || update.progress >= 1) return;
    final arrival = _arrivals[update.task.taskId];
    if (arrival == null) return;
    // The new address was good: the next one may be over again after another long pause.
    arrival.startedOver = false;
    arrival.listener?.add(FileProgress(update.progress));
  }

  void _onStatus(bd.TaskStatusUpdate update) {
    final arrival = _arrivals[update.task.taskId];
    if (arrival == null) return;
    switch (update.status) {
      case bd.TaskStatus.complete:
        _end(arrival);
      case bd.TaskStatus.enqueued || bd.TaskStatus.running || bd.TaskStatus.waitingToRetry:
        if (_held) unawaited(_settle(arrival));
      case bd.TaskStatus.paused:
        // Asked for from here, and no longer wanted. Any other pause is the package's own, when
        // Android's time for work in the background is up: it goes on by itself a second later, and
        // a resume in between would start the file from the beginning.
        final asked = arrival.pauseAsked;
        arrival.pauseAsked = false;
        if (asked && !_held) unawaited(_settle(arrival));
      // The word of a cancel may come after the next start.
      case bd.TaskStatus.canceled:
        if (!_held) unawaited(_settle(arrival));
      case bd.TaskStatus.failed || bd.TaskStatus.notFound:
        _onFailure(arrival, update);
    }
  }

  void _onFailure(_Arrival arrival, bd.TaskStatusUpdate update) {
    arrival.pauseAsked = false;
    // The resume starts it again; one that cannot be paused fails instead.
    if (_held) return;
    final refusal = switch (update) {
      bd.TaskStatusUpdate(status: bd.TaskStatus.notFound) => 404,
      bd.TaskStatusUpdate(exception: bd.TaskHttpException(:final httpResponseCode)) =>
        httpResponseCode,
      _ => null,
    };
    // What arrived cannot be gone on with: the file has changed, or iOS asked the signed address
    // the server had sent it to, which is over after a while. A new start gets a new address.
    final outdated =
        update.exception is bd.TaskResumeException ||
        (refusal != null && refusal >= 400 && refusal < 500);
    if (outdated && !arrival.startedOver) {
      arrival.startedOver = true;
      unawaited(_startOver(arrival));
      return;
    }
    final description = update.exception?.description.toLowerCase() ?? '';
    _end(
      arrival,
      refusal != null
          ? FileDownloadRefusedException(refusal)
          : _noSpaceWords.any(description.contains)
          ? const FileDownloadNoSpaceException()
          // Everything else a system says, some of it in the language of the device: a name that is
          // not found, a broken connection, a server that is silent.
          : const FileDownloadConnectionException(),
    );
  }

  Future<void> _startOver(_Arrival arrival) {
    arrival.turn = arrival.turn.then((_) async {
      try {
        // Forgets the part that is here.
        await _downloads.cancelTaskWithId(arrival.task.taskId);
      } on Object catch (error, stackTrace) {
        _end(arrival, error, stackTrace);
      }
    });
    return _settle(arrival);
  }

  /// Ends the telling of a file, with [error] when it has not arrived.
  void _end(_Arrival arrival, [Object? error, StackTrace? stackTrace]) {
    if (!_isWanted(arrival)) return;
    _arrivals.remove(arrival.task.taskId);
    final listener = arrival.listener;
    if (error != null) listener?.addError(error, stackTrace);
    unawaited(listener?.close());
  }
}

/// How the package and the systems speak of a full storage.
const List<String> _noSpaceWords = <String>['insufficient space', 'no space left', 'enospc'];

/// A file on its way.
final class _Arrival {
  _Arrival(this.task);

  final bd.DownloadTask task;

  /// Who is told of it, if anyone.
  // Closed in _end and in cancel.
  // ignore: close_sinks
  StreamController<FileProgress>? listener;

  /// What was asked of the package for this file, one after the other.
  Future<void> turn = Future<void>.value();

  /// Whether a pause was asked for that the package has not told of yet.
  bool pauseAsked = false;

  /// Whether the part that was here has been given up, and nothing has arrived since.
  bool startedOver = false;
}
