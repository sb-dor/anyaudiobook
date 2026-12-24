import 'dart:async';
import 'dart:io';
import 'dart:typed_data';

import 'package:anyaudiobook/voice_download/data/file_downloader.dart';
import 'package:anyaudiobook/voice_download/data/pieced_file.dart';
import 'package:background_downloader/background_downloader.dart' as bd;
import 'package:meta/meta.dart';

/// The tasks of this downloader within the package.
const String _group = 'files';

/// The size of a piece. Whatever ends a download costs what had arrived of the pieces on their way,
/// so they are small; and each is a request of its own, so they are not smaller.
const int _sizeOfPiece = 2 * 1024 * 1024;

/// How many pieces are on their way at once where the package decides it. On iOS the system does: a
/// queue of the package would stand still while the app does not run.
const int _atOnce = 3;

/// Room that has to stay free on the device after a piece has arrived, in MB.
const int _spareSpace = 20;

/// How often a piece is tried again: after 2, 4, 8, 16 and 32 seconds. Android and iOS wait for a
/// connection by themselves first, so there the row runs only while there is one.
const int _retries = 5;

/// The code of a full disk, the same on every system the app runs on.
const int _noSpaceLeft = 28;

/// [IFileDownloader] over `background_downloader`: Android's WorkManager, a background session on
/// iOS, isolates of the app on the desktop.
///
/// The package and the systems forget, lose and misreport what they had of a file when the app is
/// killed, the connection is gone for long or the storage is full. So a file is asked for in pieces
/// ([PiecedFile]) and only finished ones count. The systems get all of them at once and go on
/// without the app; whatever they still have after a stop or a restart of the app is given up, and
/// what is not here is asked for anew.
final class BackgroundFileDownloader implements IFileDownloader {
  /// [folder], below [supportDirectory], is where files stand while they arrive. The others are for
  /// tests.
  BackgroundFileDownloader({
    required this._supportDirectory,
    required this._folder,
    this._pieceBytes = _sizeOfPiece,
    this._package,
    this._hasRoom,
  });

  final String _supportDirectory;
  final String _folder;
  final int _pieceBytes;
  final bd.FileDownloader? _package;
  final Future<bool> Function()? _hasRoom;

  /// Opened with the first download: most starts of the app need none.
  late final bd.FileDownloader _downloads = _package ?? bd.FileDownloader();

  /// Whether the package is set up and has only what it was given since.
  bool _isReady = false;

  final Set<_Arrival> _arrivals = <_Arrival>{};

  /// The pieces on their way, by the id of their task. The id is new each time a piece is asked for:
  /// a late word of a task that was given up finds nothing here.
  final Map<String, (_Arrival, int)> _pieces = <String, (_Arrival, int)>{};

  /// What is done with the files and the package, one after the other.
  Future<void> _turn = Future<void>.value();

  Future<bool>? _roomCheck;

  /// Completes once everything asked for so far is done.
  @visibleForTesting
  Future<void> get settled => _turn;

  @override
  Stream<int> download(Uri from, {required String to, required int bytes}) {
    final arrival = _Arrival(
      from: from,
      place: '$_supportDirectory/$to',
      file: PiecedFile(
        path: '$_supportDirectory/$_piecesFolder/${to.split('/').last}',
        bytes: bytes,
        pieceBytes: _pieceBytes,
      ),
    );
    arrival.listener.onListen = () {
      _arrivals.add(arrival);
      _inTurnFor(arrival, () => _start(arrival));
    };
    return arrival.listener.stream;
  }

  String get _piecesFolder => '$_folder/pieces';

  @override
  Future<void> stop() {
    _arrivals.toList().forEach(_end);
    return _inTurn(_prepare);
  }

  /// Runs [body] once what was asked for before is done.
  Future<void> _inTurn(Future<void> Function() body) {
    final done = _turn.then((_) => body());
    _turn = done.then((_) {}, onError: (_, _) {});
    return done;
  }

  /// Runs [body] in turn unless [arrival] has ended by then; an error of it ends [arrival].
  void _inTurnFor(_Arrival arrival, Future<void> Function() body) => unawaited(
    _inTurn(() async {
      if (!_arrivals.contains(arrival)) return;
      try {
        await body();
      } on Object catch (error, stackTrace) {
        _end(arrival, error, stackTrace);
      }
    }),
  );

  /// Sets the package up, and gives up what it has: also from an earlier run of the app, whatever
  /// its records say of that.
  Future<void> _prepare() async {
    _isReady = false;
    final temporary = '$_supportDirectory/$_folder/partial';
    _downloads.registerCallbacks(
      group: _group,
      taskStatusCallback: _onStatus,
      taskProgressCallback: _onProgress,
    );
    await _downloads.configure(
      globalConfig: <(String, Object)>[
        // Ours to clean, on the disk of the finished file, and out of the backups with it. The
        // cache folder would be the system's to empty at any time.
        (bd.Config.tempFilePath, temporary),
        (bd.Config.checkAvailableSpace, _spareSpace),
      ],
      androidConfig: (bd.Config.holdingQueue, (_atOnce, null, null)),
      iOSConfig: (bd.Config.excludeFromCloudBackup, bd.Config.always),
      desktopConfig: (bd.Config.holdingQueue, (_atOnce, null, null)),
    );
    // What the system told while the app was closed; the disk says it better.
    await _downloads.resumeFromBackground();
    await _downloads.reset(group: _group);
    // Of tasks that were killed.
    final leftovers = Directory(temporary);
    if (leftovers.existsSync()) await leftovers.delete(recursive: true);
    _isReady = true;
  }

  Future<void> _start(_Arrival arrival) async {
    if (!_isReady) await _prepare();
    arrival.missing.addAll(await arrival.file.missing());
    _tell(arrival);
    if (!await _finish(arrival)) await _ask(arrival, arrival.missing);
  }

  /// Puts [arrival] together and ends it if every piece is here.
  Future<bool> _finish(_Arrival arrival) async {
    if (arrival.missing.isNotEmpty) return false;
    await arrival.file.joinTo(arrival.place);
    _end(arrival);
    return true;
  }

  Future<void> _ask(_Arrival arrival, Iterable<int> pieces) async {
    if (!_arrivals.contains(arrival)) return;
    final tasks = <bd.DownloadTask>[for (final piece in pieces) _taskOf(arrival, piece)];
    final taken = await _downloads.enqueueAll(tasks);
    if (taken.contains(false)) throw StateError('The system did not take every piece of a file');
  }

  bd.DownloadTask _taskOf(_Arrival arrival, int piece) {
    final (first, last) = arrival.file.rangeOf(piece);
    final task = bd.DownloadTask(
      url: '${arrival.from}',
      headers: <String, String>{'Range': 'bytes=$first-$last'},
      filename: arrival.file.pieceAt(piece).uri.pathSegments.last,
      directory: _piecesFolder,
      // Never the full path: iOS moves the folder of the app with an update.
      baseDirectory: bd.BaseDirectory.applicationSupport,
      group: _group,
      updates: bd.Updates.statusAndProgress,
      retries: _retries,
    );
    _pieces[task.taskId] = (arrival, piece);
    return task;
  }

  void _onProgress(bd.TaskProgressUpdate update) {
    // Below 0 stands for a status, and 0 is told as every try starts.
    if (update.progress <= 0) return;
    if (_pieces[update.task.taskId] case (final arrival, final piece)) {
      arrival.onTheWay[piece] = (arrival.file.lengthOf(piece) * update.progress).floor();
      _tell(arrival);
    }
  }

  void _onStatus(bd.TaskStatusUpdate update) {
    final id = update.task.taskId;
    if (_pieces[id] case (final arrival, final piece)) {
      switch (update.status) {
        case bd.TaskStatus.enqueued || bd.TaskStatus.running:
          return;
        case bd.TaskStatus.complete:
          _pieces.remove(id);
          _inTurnFor(arrival, () => _take(arrival, piece, update.responseStatusCode));
        // A full storage is tried again like everything else, and may keep the package from ever
        // doing so.
        case bd.TaskStatus.waitingToRetry:
          unawaited(_checkRoom());
        // By the system: nothing here asks for it and still listens.
        case bd.TaskStatus.canceled || bd.TaskStatus.paused:
          _pieces.remove(id);
          _inTurnFor(arrival, () => _ask(arrival, <int>[piece]));
        case bd.TaskStatus.failed || bd.TaskStatus.notFound:
          _end(arrival, _reasonOf(update));
      }
    }
  }

  /// Takes the piece the package has put in its place.
  Future<void> _take(_Arrival arrival, int piece, int? statusCode) async {
    switch (await arrival.file.accept(piece)) {
      case PieceArrival.right:
        arrival.missing.remove(piece);
      case PieceArrival.whole:
        arrival.missing.clear();
        // Each of the others would bring the whole file again.
        final others = _forgetPieces(arrival);
        if (others.isNotEmpty) await _downloads.cancelTasksWithIds(others);
      case PieceArrival.wrong:
        throw FileDownloadRefusedException(statusCode ?? HttpStatus.ok);
    }
    arrival.onTheWay.remove(piece);
    _tell(arrival);
    await _finish(arrival);
  }

  FileDownloadException _reasonOf(bd.TaskStatusUpdate update) => switch (update) {
    bd.TaskStatusUpdate(status: bd.TaskStatus.notFound) => const FileDownloadRefusedException(
      HttpStatus.notFound,
    ),
    bd.TaskStatusUpdate(exception: bd.TaskHttpException(:final httpResponseCode)) =>
      FileDownloadRefusedException(httpResponseCode),
    // The package's own words, when less than [_spareSpace] would stay free.
    bd.TaskStatusUpdate(exception: bd.TaskException(:final description))
        when description.startsWith('Insufficient space') =>
      const FileDownloadNoSpaceException(),
    // Everything else a system says, some of it in the language of the device: a name that is not
    // found, a broken connection, a server that is silent.
    _ => const FileDownloadConnectionException(),
  };

  Future<void> _checkRoom() async {
    if (await hasRoom()) return;
    for (final arrival in _arrivals.toList()) {
      _end(arrival, const FileDownloadNoSpaceException());
    }
  }

  @override
  Future<bool> hasRoom() =>
      _roomCheck ??= (_hasRoom ?? _writes)().whenComplete(() => _roomCheck = null);

  /// Whether as much can be written as has to be free for the next piece: there is no other way to
  /// ask that is the same on every system.
  Future<bool> _writes() async {
    final test = File('$_supportDirectory/$_folder/room');
    try {
      await test.parent.create(recursive: true);
      final file = await test.open(mode: FileMode.write);
      try {
        final megabyte = Uint8List(1024 * 1024);
        final needed = _spareSpace * megabyte.length + _atOnce * _sizeOfPiece;
        for (var written = 0; written < needed; written += megabyte.length) {
          await file.writeFrom(megabyte);
        }
        await file.flush();
      } finally {
        await file.close();
      }
      return true;
    } on FileSystemException catch (error) {
      return error.osError?.errorCode != _noSpaceLeft;
    } finally {
      try {
        await test.delete();
      } on FileSystemException {
        // It was never made.
      }
    }
  }

  void _tell(_Arrival arrival) {
    if (_arrivals.contains(arrival)) arrival.listener.add(arrival.bytesHere);
  }

  /// Ends the telling of a file, with [error] when it has not arrived. What the package still has of
  /// it is given up by [stop].
  void _end(_Arrival arrival, [Object? error, StackTrace? stackTrace]) {
    if (!_arrivals.remove(arrival)) return;
    _forgetPieces(arrival);
    if (error != null) arrival.listener.addError(error, stackTrace);
    unawaited(arrival.listener.close());
  }

  /// Hears no more of the pieces of [arrival] that are on their way; gives the ids of their tasks.
  List<String> _forgetPieces(_Arrival arrival) {
    final ids = <String>[
      for (final MapEntry(key: id, value: (owner, _)) in _pieces.entries)
        if (owner == arrival) id,
    ]..forEach(_pieces.remove);
    return ids;
  }
}

/// A file on its way.
final class _Arrival {
  _Arrival({required this.from, required this.place, required this.file});

  final Uri from;

  /// Where the finished file belongs.
  final String place;
  final PiecedFile file;

  // Closed when the arrival ends.
  // ignore: close_sinks
  final StreamController<int> listener = StreamController<int>();

  /// The numbers of the pieces that are not here.
  final Set<int> missing = <int>{};

  /// The bytes that are here of some of the [missing].
  final Map<int, int> onTheWay = <int, int>{};

  int get bytesHere =>
      file.bytes -
      missing.fold(0, (sum, piece) => sum + file.lengthOf(piece) - (onTheWay[piece] ?? 0));
}
