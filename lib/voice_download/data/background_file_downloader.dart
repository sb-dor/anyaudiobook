import 'dart:async';
import 'dart:io';

import 'package:anyaudiobook/voice_download/data/earlier_tasks.dart';
import 'package:anyaudiobook/voice_download/data/file_downloader.dart';
import 'package:anyaudiobook/voice_download/data/free_space.dart';
import 'package:anyaudiobook/voice_download/data/pieced_file.dart';
import 'package:background_downloader/background_downloader.dart' as bd;
import 'package:clock/clock.dart';
import 'package:meta/meta.dart';

/// The tasks of this downloader within the package.
const String _group = 'files';

/// The size of a piece. Whatever ends a download costs what had arrived of the pieces on their way,
/// so they are small; and each is a request of its own, so they are not smaller.
const int _sizeOfPiece = 2 * 1024 * 1024;

/// How many pieces are on their way at once.
const int _atOnce = 3;

/// The same on iOS while the app is in front. It would take all, but from a server that speaks HTTP/2
/// it fetches all it has at the same time: nearly everything would be half here, and lost with a
/// pause. Without the app it needs all: it wakes the app for more only once these have arrived, and
/// waits longer each time.
const int _atOnceOnIos = 6;

/// Room that has to stay free on the device after a piece has arrived, in MB.
const int _spareSpace = 20;

/// How often a piece is tried again: after 2, 4, 8, 16 and 32 seconds. Android and iOS wait for a
/// connection by themselves first, so there the row runs only while there is one.
const int _retries = 5;

/// After how long without a word of any piece the package is asked what it still has.
const Duration _silence = Duration(seconds: 30);

/// [IFileDownloader] over `background_downloader`: Android's WorkManager, a background session on
/// iOS, isolates of the app on the desktop.
///
/// The package and the systems forget, lose and misreport what they had of a file when the app is
/// killed, the connection is gone for long or the storage is full. So a file is asked for in pieces
/// ([PiecedFile]) and only finished ones count. They are asked for all at once, so that the systems
/// go on without the app; iOS gets most of them as the app leaves the front, see [handOver]. What
/// the package still has after a restart of the app is given up, and what is not here is asked for
/// anew; on iOS it is taken over, see [_takeOver]. The package also loses pieces without a word, see
/// [_look].
final class BackgroundFileDownloader implements IFileDownloader {
  /// [folder], below [supportDirectory], is where files stand while they arrive. The others are for
  /// tests.
  BackgroundFileDownloader({
    required this._supportDirectory,
    required this._folder,
    this._pieceBytes = _sizeOfPiece,
    this._package,
    this._freeSpace = freeSpaceOf,
    bool? isIos,
  }) : _isIos = isIos ?? Platform.isIOS;

  final String _supportDirectory;
  final String _folder;
  final int _pieceBytes;
  final bd.FileDownloader? _package;
  final int? Function(String folder) _freeSpace;
  final bool _isIos;

  /// Opened with the first download: most starts of the app need none.
  late final bd.FileDownloader _downloads = _package ?? bd.FileDownloader();

  /// Whether the package is set up and has only what it was given since.
  bool _isReady = false;

  /// What iOS still has from an earlier run of the app.
  final EarlierTasks _earlier = EarlierTasks();

  Timer? _untilSilence;

  /// How many pieces iOS may have at once now, `null` for all.
  int? _limitOnIos = _atOnceOnIos;

  final Set<_Arrival> _arrivals = <_Arrival>{};

  /// The pieces on their way, by the id of their task. The id is new each time a piece is asked for:
  /// a late word of a task that was given up finds nothing here.
  final Map<String, (_Arrival, int)> _pieces = <String, (_Arrival, int)>{};

  /// What is done with the files and the package, one after the other.
  Future<void> _turn = Future<void>.value();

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
    _limitOnIos = _atOnceOnIos;
    return _inTurn(() => _prepare(keepsTasks: false));
  }

  @override
  void handOver() => _letIosHave(null);

  @override
  void lookAgain() {
    _letIosHave(_atOnceOnIos);
    unawaited(_inTurn(_look));
  }

  /// Lets iOS have [pieces] at once, `null` for all, until the next [stop].
  void _letIosHave(int? pieces) {
    if (!_isIos || _arrivals.isEmpty) return;
    _limitOnIos = pieces;
    _downloads
        .configure(iOSConfig: (bd.Config.holdingQueue, (pieces, null, null)))
        // It goes on with the limit it has.
        .ignore();
  }

  /// Runs [body] once what was asked for before is done.
  Future<void> _inTurn(Future<void> Function() body) {
    final done = _turn.then((_) => body());
    _turn = done.then((_) {}, onError: (_, _) {});
    return done;
  }

  /// Runs [body] in turn unless [arrival] has ended by then; an error of it ends [arrival].
  void _inTurnFor(_Arrival arrival, Future<void> Function() body) =>
      unawaited(_inTurn(() => _runFor(arrival, body)));

  Future<void> _runFor(_Arrival arrival, Future<void> Function() body) async {
    if (!_arrivals.contains(arrival)) return;
    try {
      await body();
    } on Object catch (error, stackTrace) {
      _end(arrival, error, stackTrace);
    }
  }

  /// Sets the package up. Gives up what it has, also from an earlier run of the app, whatever its
  /// records say of that; or, if it [keepsTasks], leaves it to the downloads to take that over.
  Future<void> _prepare({required bool keepsTasks}) async {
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
      iOSConfig: <(String, Object)>[
        (bd.Config.excludeFromCloudBackup, bd.Config.always),
        (bd.Config.holdingQueue, (_limitOnIos, null, null)),
      ],
      desktopConfig: (bd.Config.holdingQueue, (_atOnce, null, null)),
    );
    // What the system told while the app was closed; the disk says it better.
    await _downloads.resumeFromBackground();
    if (keepsTasks) {
      _earlier.list(await _downloads.allTasks(group: _group));
      // By then every download has started and taken over what it wants.
      Timer(_silence, () => _inTurn(_giveUpRest).ignore());
    } else {
      _earlier.clear();
      await _downloads.reset(group: _group);
    }
    // Of tasks that were killed.
    try {
      await Directory(temporary).delete(recursive: true);
    } on FileSystemException {
      // There is none, or a task that is just ending still writes there: the next time then.
    }
    _isReady = true;
  }

  Future<void> _start(_Arrival arrival) async {
    if (!_isReady) await _prepare(keepsTasks: _isIos);
    // First, so that what arrives from now on is heard.
    await _takeOver(arrival);
    arrival.missing.addAll(await arrival.file.missing());
    _tell(arrival);
    // Of pieces that are here the package only has the record left.
    final useless = <String>[
      for (final MapEntry(key: id, value: piece) in _onTheWayOf(arrival).entries)
        if (!arrival.missing.contains(piece)) id,
    ]..forEach(_pieces.remove);
    if (useless.isNotEmpty) await _downloads.cancelTasksWithIds(useless);
    if (await _finish(arrival)) return;
    await _ask(arrival, arrival.missing.difference(_onTheWayOf(arrival).values.toSet()));
  }

  /// Goes on with the pieces of [arrival] that iOS was asked for in an earlier run of the app.
  ///
  /// It has gone on without the app, and hands over what arrived only when the app opens its
  /// session, which the look at the tasks in [_prepare] does. The package then takes the pieces it
  /// has a record of, so the records must not be deleted before. Of tasks that are no more, as after
  /// the app was swiped away, iOS says in the same moment that they are cancelled.
  Future<void> _takeOver(_Arrival arrival) async {
    final pieces = <String, int>{};
    final wanted = <bd.Task>[];
    for (var piece = 0; piece < arrival.file.count; piece++) {
      final task = _taskOf(arrival, piece);
      pieces[task.filename] = piece;
      wanted.add(task);
    }
    final (taken, useless) = _earlier.takeOver(arrival.place.split('/').last, wanted);
    for (final task in taken) {
      _pieces[task.taskId] = (arrival, pieces[task.filename]!);
    }
    if (useless.isNotEmpty) await _downloads.cancelTasksWithIds(useless);
    _awaitWord();
  }

  /// Gives up what no download wants: of another version of the app, or of a file that is here.
  Future<void> _giveUpRest() async {
    final rest = _earlier.takeRest();
    if (rest.isNotEmpty) await _downloads.cancelTasksWithIds(rest);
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
    final tasks = <bd.DownloadTask>[];
    for (final piece in pieces) {
      final task = _taskOf(arrival, piece);
      _pieces[task.taskId] = (arrival, piece);
      tasks.add(task);
    }
    if (tasks.isEmpty) return;
    final taken = await _downloads.enqueueAll(tasks);
    _awaitWord();
    if (taken.contains(false)) throw StateError('The system did not take every piece of a file');
  }

  bd.DownloadTask _taskOf(_Arrival arrival, int piece) {
    final (first, last) = arrival.file.rangeOf(piece);
    return bd.DownloadTask(
      url: '${arrival.from}',
      headers: <String, String>{'Range': 'bytes=$first-$last'},
      filename: _nameOf(arrival, piece),
      directory: _piecesFolder,
      // Never the full path: iOS moves the folder of the app with an update.
      baseDirectory: bd.BaseDirectory.applicationSupport,
      group: _group,
      updates: bd.Updates.statusAndProgress,
      retries: _retries,
    );
  }

  String _nameOf(_Arrival arrival, int piece) => arrival.file.pieceAt(piece).uri.pathSegments.last;

  /// Waits for the next word of the package.
  void _awaitWord() {
    _untilSilence?.cancel();
    final since = clock.now();
    _untilSilence = Timer(_silence, () {
      // Later than that when the app slept: what it was told meanwhile may still be on its way.
      final slept = clock.now().difference(since) > _silence * 2;
      unawaited(_inTurn(() => _look(replacesDead: !slept)));
    });
  }

  /// Compares what is wanted with what is here and what the package has, and asks anew for the rest.
  /// The package may lose a piece without a word when it cannot write its records. A piece that
  /// waits, for a connection or its turn, is not lost: the package has it.
  ///
  /// [replacesDead] also asks anew for tasks of an earlier run of the app with nothing behind them.
  Future<void> _look({bool replacesDead = false}) async {
    if (_pieces.isEmpty) return;
    _awaitWord();
    try {
      final tasks = await _downloads.allTasks(group: _group);
      final dead = replacesDead ? _earlier.takeDead(_pieces.keys) : const <String>[];
      if (dead.isNotEmpty) await _downloads.cancelTasksWithIds(dead);
      final has = <String>{for (final task in tasks) task.taskId}..removeAll(dead);
      for (final arrival in _arrivals.toList()) {
        await _runFor(arrival, () => _recover(arrival, has, dead));
      }
    } on Object {
      // It cannot say now. The next time then.
    }
  }

  /// Takes the pieces of [arrival] that are in their place, though nobody said so, and asks anew for
  /// those that are neither here nor among the tasks the package [has]. One that was lost before and
  /// has brought nothing since ends [arrival]: the package cannot keep its records. Of a [dead] task
  /// it had the record, so that one was not lost.
  Future<void> _recover(_Arrival arrival, Set<String> has, List<String> dead) async {
    final gone = <int, String>{};
    for (final MapEntry(key: id, value: piece) in _onTheWayOf(arrival).entries) {
      final isHere = await arrival.file.isHere(piece);
      // A word of the package may have come meanwhile.
      if (!isHere && has.contains(id) || _pieces.remove(id) == null) continue;
      if (isHere) {
        await _downloads.cancelTasksWithIds(<String>[id]);
        await _take(arrival, piece, null);
      } else {
        gone[piece] = id;
      }
    }
    final lost = <int, String>{...gone}..removeWhere((_, id) => dead.contains(id));
    if (lost.keys.any(arrival.lost.containsKey)) {
      // iOS does not say how full its storage is, and nothing else is likely.
      if (_isIos) throw const FileDownloadNoSpaceException();
      throw StateError('The package keeps no record of a piece');
    }
    arrival.lost.addAll(lost);
    await _ask(arrival, gone.keys);
  }

  /// The numbers of the pieces of [arrival] that are on their way, by the ids of their tasks.
  Map<String, int> _onTheWayOf(_Arrival arrival) => <String, int>{
    for (final MapEntry(key: id, value: (owner, piece)) in _pieces.entries)
      if (owner == arrival) id: piece,
  };

  void _onProgress(bd.TaskProgressUpdate update) {
    // Below 0 stands for a status, and 0 is told as every try starts.
    if (update.progress <= 0) return;
    if (_pieces[update.task.taskId] case (final arrival, final piece)) {
      _heard(update.task);
      arrival.lost.remove(piece);
      arrival.onTheWay[piece] = (arrival.file.lengthOf(piece) * update.progress).floor();
      _tell(arrival);
    }
  }

  void _heard(bd.Task task) {
    _earlier.heard(task.taskId);
    _awaitWord();
  }

  void _onStatus(bd.TaskStatusUpdate update) {
    final id = update.task.taskId;
    final status = update.status;
    if (_pieces[id] case (final arrival, _)) {
      _heard(update.task);
      switch (status) {
        case bd.TaskStatus.enqueued || bd.TaskStatus.running:
          return;
        case bd.TaskStatus.complete:
          _inTurnFor(arrival, () async {
            if (_pieces.remove(id) case (_, final piece)) {
              await _take(arrival, piece, update.responseStatusCode);
            }
          });
        // A full storage is tried again like everything else, and may keep the package from ever
        // doing so.
        case bd.TaskStatus.waitingToRetry:
          _checkRoom();
        // By the system, or by the user who swiped the app away on iOS: nothing here asks for it and
        // still listens.
        case bd.TaskStatus.canceled || bd.TaskStatus.paused:
          _inTurnFor(arrival, () async {
            if (_pieces.remove(id) case (_, final piece)) {
              // The package keeps the record of a paused one.
              if (status == bd.TaskStatus.paused) await _downloads.cancelTasksWithIds(<String>[id]);
              await _ask(arrival, <int>[piece]);
            }
          });
        case bd.TaskStatus.failed || bd.TaskStatus.notFound:
          _end(arrival, _reasonOf(update));
      }
    } else if (status.isFinalState || status == bd.TaskStatus.paused) {
      _earlier.ended(id);
      // The word was on its way when the package was asked: it had not lost the piece.
      for (final arrival in _arrivals) {
        arrival.lost.removeWhere((_, lost) => lost == id);
      }
    }
  }

  /// Takes the piece the package has put in its place.
  Future<void> _take(_Arrival arrival, int piece, int? statusCode) async {
    switch (await arrival.file.accept(piece)) {
      case PieceArrival.right:
        arrival.missing.remove(piece);
      case PieceArrival.whole:
        // All have arrived with this one.
        arrival.missing
          ..forEach((other) => _earlier.arrived(_nameOf(arrival, other)))
          ..clear();
        // Each of the others would bring the whole file again.
        final others = _forgetPieces(arrival);
        if (others.isNotEmpty) await _downloads.cancelTasksWithIds(others);
      case PieceArrival.wrong:
        throw FileDownloadRefusedException(statusCode ?? HttpStatus.ok);
    }
    _earlier.arrived(_nameOf(arrival, piece));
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

  void _checkRoom() {
    if (hasRoom) return;
    for (final arrival in _arrivals.toList()) {
      _end(arrival, const FileDownloadNoSpaceException());
    }
  }

  @override
  bool get hasRoom {
    final free = _freeSpace(_supportDirectory);
    return free == null || free >= _spareSpace * 1024 * 1024 + _atOnce * _sizeOfPiece;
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
  List<String> _forgetPieces(_Arrival arrival) =>
      _onTheWayOf(arrival).keys.toList()..forEach(_pieces.remove);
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

  /// Those of the [missing] that the package has lost once and that have brought nothing since, with
  /// the ids of the tasks it lost.
  final Map<int, String> lost = <int, String>{};

  /// The bytes that are here of some of the [missing].
  final Map<int, int> onTheWay = <int, int>{};

  int get bytesHere =>
      file.bytes -
      missing.fold(0, (sum, piece) => sum + file.lengthOf(piece) - (onTheWay[piece] ?? 0));
}
