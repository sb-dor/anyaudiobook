import 'dart:async';
import 'dart:io';
import 'dart:isolate';
import 'dart:math';

import 'package:anyaudiobook/voice_download/data/file_downloader.dart';
import 'package:anyaudiobook/voice_download/models/voice_download_problem.dart';
import 'package:anyaudiobook/voice_download/models/voice_files.dart';
import 'package:crypto/crypto.dart';
import 'package:meta/meta.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// The files of the voices on this device.
abstract interface class IVoiceDownloadRepository {
  /// The folder of the voices; `null` unless every file in it is the right one.
  Future<String?> readyDirectory();

  /// The download that was under way when the app was closed; `null` when there was none.
  Future<UnfinishedDownload?> unfinished();

  /// Downloads what is missing and tells how many of the [voiceBytes] are there. Goes on where an
  /// earlier download stopped, paused or not. Cancelling the subscription only stops the telling.
  ///
  /// The stream closes once every file is checked. It fails with a [VoiceDownloadException], a
  /// [FileDownloadRefusedException] or a [VoiceStorageException].
  Stream<int> download();

  /// Lets a download under way go on without the app, which is leaving the front.
  void handOver();

  /// Makes sure that a download under way still is: the app is back in front.
  void lookAgain();

  /// Holds the download until the next [download]. Whoever listens to one stops that first.
  Future<void> pause();

  /// Stops the download and deletes the voices. Whoever listens to a [download] stops that first.
  Future<void> remove();
}

/// A download that has not ended.
@immutable
final class UnfinishedDownload {
  const UnfinishedDownload({required this.done, required this.paused});

  /// The bytes that had arrived, at least.
  final int done;

  /// Whether the user has paused it.
  final bool paused;
}

/// A file of the voices could not be read or deleted. The error of the system names the folder, and
/// so the user: only its code is kept.
final class VoiceStorageException implements Exception {
  const VoiceStorageException(this.osErrorCode);

  final int? osErrorCode;

  @override
  String toString() => 'VoiceStorageException(OS error $osErrorCode)';
}

/// The folder of everything about the voices, below the app's support folder. Backups leave it out
/// by this name (`android/app/src/main/res/xml/`).
const String voicesRoot = 'voices';

const String _folder = '$voicesRoot/supertonic-3';

/// The code of a full disk, the same on every system the app runs on.
const int _noSpaceLeft = 28;

/// How far the count has to go to be stored: what the user reads is in MB.
const int _storedStep = 1000000;

/// More than a pause or a kill usually costs: six pieces of 2 MB on iOS, and the count between two
/// stored ones. On iOS it can cost more once the app has left the front.
const int _usualLoss = 16000000;

const String _markKey = 'voices.download';
const String _doneKey = 'voices.done';
const String _checkedKey = 'voices.checked.';
const String _running = 'running';
const String _paused = 'paused';

/// [IVoiceDownloadRepository] over a folder of the app and its preferences.
final class VoiceDownloadRepositoryImpl implements IVoiceDownloadRepository {
  /// [files] and [hash], which gives the SHA-256 of the file at a path, are for tests.
  const VoiceDownloadRepositoryImpl({
    required this._downloader,
    required this._preferences,
    required this._supportDirectory,
    required this._baseUrl,
    this._files = voiceFiles,
    this._hash = hashOfFile,
  });

  final IFileDownloader _downloader;
  final SharedPreferencesWithCache _preferences;
  final String _supportDirectory;
  final String _baseUrl;
  final List<VoiceFile> _files;
  final Future<String> Function(String path) _hash;

  @override
  Future<String?> readyDirectory() => _hidingPaths(() async {
    for (final file in _files) {
      if (!await _isRight(file)) return null;
    }
    await _forgetDownload();
    return '$_supportDirectory/$_folder';
  });

  @override
  Future<UnfinishedDownload?> unfinished() async => switch (_preferences.get(_markKey)) {
    final String mark => UnfinishedDownload(done: _storedDone, paused: mark == _paused),
    _ => null,
  };

  int get _storedDone => switch (_preferences.get(_doneKey)) {
    final int done => done,
    _ => 0,
  };

  @override
  Stream<int> download() {
    final run = _DownloadRun(files: _files, lastDone: _storedDone);
    run.controller
      ..onListen = () {
        unawaited(_run(run));
      }
      ..onCancel = run.stop;
    return run.controller.stream;
  }

  Future<void> _run(_DownloadRun run) async {
    try {
      await _preferences.setString(_markKey, _running);
      final missing = <VoiceFile>[];
      for (final file in _files) {
        if (await _isRight(file)) {
          run.checked(file);
        } else {
          missing.add(file);
        }
      }
      if (run.isStopped) return;
      await _tell(run);
      // All at once, so that the system has every file and goes on without the app.
      await Future.any(<Future<void>>[
        run.stopped,
        Future.wait(<Future<void>>[
          for (final file in missing) _fetch(file, run),
        ], eagerError: true),
      ]);
      if (run.isStopped) return;
      await _forgetDownload();
    } on Object catch (error, stackTrace) {
      if (run.isStopped) return;
      final reason = _reasonOf(error);
      // The others wait for the next start. Before the failure is told: a new start that comes after
      // it must win. That one tries again what fails here.
      _downloader.stop().ignore();
      await run.stop();
      // The next start would fetch the wrong file for nothing.
      if (reason case VoiceDownloadException(problem: VoiceDownloadProblem.damaged)) {
        await _forgetDownload();
      }
      run.controller.addError(reason, stackTrace);
    } finally {
      unawaited(run.controller.close());
    }
  }

  /// What to say of [error]. A full storage has many faces: a connection that broke, a database
  /// that cannot be written, a sentence in the language of the device.
  Object _reasonOf(Object error) {
    final reason = _translated(error);
    if (reason case VoiceDownloadException(
      problem: VoiceDownloadProblem.damaged || VoiceDownloadProblem.noSpace,
    )) {
      return reason;
    }
    return _downloader.hasRoom
        ? reason
        : const VoiceDownloadException(VoiceDownloadProblem.noSpace);
  }

  /// Fetches [file], a second time when the first one is wrong.
  Future<void> _fetch(VoiceFile file, _DownloadRun run) async {
    for (var fetched = 0; ; fetched++) {
      // Right before the deleting, also the first time: the system may have finished the file since
      // the look at all of them.
      final isRight = await _isRight(file);
      if (run.isStopped) return;
      if (isRight) {
        run.checked(file);
        return _tell(run);
      }
      if (fetched > 0) run.lost(file);
      // A wrong or a short one may stand there.
      await _delete(_place(file));
      if (run.isStopped) return;
      if (fetched == 2) throw const VoiceDownloadException(VoiceDownloadProblem.damaged);
      final arrival = _downloader.download(
        Uri.parse('$_baseUrl/${file.name}'),
        to: '$_folder/${file.name}',
        bytes: file.bytes,
      );
      await run.follow(arrival, (done) {
        run.progressed(file, done);
        unawaited(_tell(run));
      });
      if (run.isStopped) return;
    }
  }

  /// Tells the count and stores it now and then.
  Future<void> _tell(_DownloadRun run) async {
    final done = run.count();
    if (run.isStopped) return;
    run.controller.add(done);
    if (done ~/ _storedStep != _storedDone ~/ _storedStep || _storedDone == 0) {
      await _preferences.setInt(_doneKey, done);
    }
  }

  @override
  void handOver() => _downloader.handOver();

  @override
  void lookAgain() => _downloader.lookAgain();

  @override
  Future<void> pause() => _hidingPaths(() async {
    try {
      await _preferences.setString(_markKey, _paused);
    } finally {
      await _downloader.stop();
    }
  });

  @override
  Future<void> remove() => _hidingPaths(() async {
    await _downloader.stop();
    await _forgetDownload();
    for (final file in _files) {
      await _preferences.remove('$_checkedKey${file.name}');
    }
    await _delete(Directory('$_supportDirectory/$voicesRoot'));
  });

  Future<void> _forgetDownload() async {
    await _preferences.remove(_markKey);
    await _preferences.remove(_doneKey);
  }

  File _place(VoiceFile file) => File('$_supportDirectory/$_folder/${file.name}');

  /// Whether [file] stands in its place with the right content. The content is hashed once: after
  /// that its size and the time of its last change tell.
  Future<bool> _isRight(VoiceFile file) async {
    final path = _place(file).path;
    final stat = await FileStat.stat(path);
    if (stat.type != FileSystemEntityType.file || stat.size != file.bytes) return false;
    final key = '$_checkedKey${file.name}';
    final check = '${file.sha256} ${stat.size} ${stat.modified.millisecondsSinceEpoch}';
    if (_preferences.get(key) == check) return true;
    if (await _hash(path) != file.sha256) return false;
    await _preferences.setString(key, check);
    return true;
  }
}

/// The SHA-256 of the file at [path], in hexadecimal digits. Outside the repository, so that nothing
/// of it goes to the other isolate.
Future<String> hashOfFile(String path) =>
    Isolate.run(() async => '${await sha256.bind(File(path).openRead()).first}');

Future<void> _delete(FileSystemEntity entity) async {
  try {
    await entity.delete(recursive: true);
  } on PathNotFoundException {
    // There was nothing to delete.
  }
}

/// Runs [body] with its errors [_translated].
Future<T> _hidingPaths<T>(Future<T> Function() body) async {
  try {
    return await body();
  } on FileSystemException catch (error, stackTrace) {
    Error.throwWithStackTrace(_translated(error), stackTrace);
  }
}

/// What the app says of [error].
Object _translated(Object error) => switch (error) {
  FileDownloadNoSpaceException() ||
  FileSystemException(
    osError: OSError(errorCode: _noSpaceLeft),
  ) => const VoiceDownloadException(VoiceDownloadProblem.noSpace),
  FileDownloadConnectionException() => const VoiceDownloadException(
    VoiceDownloadProblem.noConnection,
  ),
  FileSystemException(:final osError) => VoiceStorageException(osError?.errorCode),
  _ => error,
};

/// One download from its start to its end: how far each file is, and what listens to them.
final class _DownloadRun {
  _DownloadRun({required List<VoiceFile> files, required this._lastDone})
    : _done = <VoiceFile, int?>{for (final file in files) file: null};

  // Closed by the repository when the run ends.
  // ignore: close_sinks
  final StreamController<int> controller = StreamController<int>();
  final Completer<void> _stopped = Completer<void>();
  final Set<StreamSubscription<int>> _arrivals = <StreamSubscription<int>>{};

  /// The bytes there are of each file; `null` until it has told.
  final Map<VoiceFile, int?> _done;

  /// The highest count so far, also of an earlier download.
  int _lastDone;

  Future<void> get stopped => _stopped.future;

  bool get isStopped => _stopped.isCompleted;

  /// The bytes there are. The count stands still while what was on its way at a pause, a kill or a
  /// failed try is fetched again. After a larger loss, or when the files are gone, it goes back to
  /// what is really here: it would stand still for too long.
  int count() {
    final sum = _done.values.fold<int>(0, (sum, done) => sum + (done ?? 0));
    final isTooHigh = !_done.values.contains(null) && _lastDone - sum > _usualLoss;
    return _lastDone = isTooHigh ? sum : max(sum, _lastDone);
  }

  void checked(VoiceFile file) => _done[file] = file.bytes;

  void progressed(VoiceFile file, int done) => _done[file] = done;

  /// [file] is wrong and starts again.
  void lost(VoiceFile file) {
    _done[file] = 0;
    _lastDone = 0;
  }

  /// Waits for the end of [arrival], or of this run.
  Future<void> follow(Stream<int> arrival, void Function(int done) onProgress) async {
    if (isStopped) return;
    final ended = Completer<void>();
    // Cancelled in [stop], or over by itself.
    // ignore: cancel_subscriptions
    final subscription = arrival.listen(
      onProgress,
      onError: (Object error, StackTrace stackTrace) {
        if (!ended.isCompleted) ended.completeError(error, stackTrace);
      },
      onDone: () {
        if (!ended.isCompleted) ended.complete();
      },
    );
    _arrivals.add(subscription);
    await Future.any(<Future<void>>[ended.future, stopped]);
    _arrivals.remove(subscription);
  }

  /// Stops listening to the files.
  Future<void> stop() async {
    if (!_stopped.isCompleted) _stopped.complete();
    for (final arrival in _arrivals.toList()) {
      await arrival.cancel();
    }
  }
}
