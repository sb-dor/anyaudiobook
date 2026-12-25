import 'dart:async';
import 'dart:io';
import 'dart:typed_data';

import 'package:anyaudiobook/_core/isolate/isolate_worker.dart';
import 'package:anyaudiobook/voice_download/models/voice_files.dart';
import 'package:meta/meta.dart';
import 'package:path_provider/path_provider.dart';
import 'package:sherpa_onnx/sherpa_onnx.dart' as sherpa;

/// Turns text into sound, one piece at a time.
abstract interface class ISpeechMaker {
  /// Speaks [text] with the [voice] of that number, into a file of its own. Whoever asked deletes
  /// the file. [language] is one of the codes of the voices, or `na` for them to work it out.
  ///
  /// Throws a [SpeechException] when it cannot.
  Future<SpokenAudio> speak(String text, {required int voice, required String language});

  /// Gives back the memory the voices take and deletes the files that are left. Waits a while for
  /// the piece that is being spoken: it cannot be stopped halfway. Always completes, and never with
  /// an error.
  Future<void> close();
}

/// A piece of speech, in a file.
@immutable
final class SpokenAudio {
  const SpokenAudio({required this.path, required this.length});

  final String path;
  final Duration length;
}

/// Why a piece of text was not spoken.
enum SpeechProblem {
  /// The files of the voices are missing or not whole, or the engine refused them.
  voices,

  /// The engine gave no sound for the text.
  noSound,

  /// The engine took too long. The next piece starts it anew.
  noAnswer,

  /// The sound could not be written or deleted.
  storage,

  /// The sound could not be played. The player's own message is left out: it may hold the path.
  playback,
}

/// A piece of text could not be spoken. Says nothing about the text, nor where the files are.
final class SpeechException implements Exception {
  const SpeechException(this.problem, {this.osErrorCode});

  final SpeechProblem problem;
  final int? osErrorCode;

  @override
  String toString() => osErrorCode == null
      ? 'SpeechException(${problem.name})'
      : 'SpeechException(${problem.name}, OS error $osErrorCode)';
}

/// Speaks with Supertonic 3 on an isolate of its own, one piece after another.
///
/// The voices are loaded with the first piece and stay in memory until [close]. The numbers behind
/// the settings are in `docs/voice-test.md`.
final class SpeechMaker implements ISpeechMaker {
  /// Takes the folder with the [voiceFiles]. Sound goes into a folder of its own in the temporary
  /// one; what an earlier run of the app left there is deleted now.
  ///
  /// [engine] answers the requests on the isolate, so it must capture nothing. A piece that takes
  /// longer than [speakTimeout] is a failure: the first one loads the voices too. Each step of
  /// [close] gets [closingTimeout]. [onError] is told of a step that failed; the zone, when not
  /// given.
  SpeechMaker(
    this._voices, {
    this._temporaryDirectory = getTemporaryDirectory,
    this._engine = _answer,
    this._speakTimeout = const Duration(seconds: 60),
    this._closingTimeout = const Duration(seconds: 5),
    void Function(Object error, StackTrace stackTrace)? onError,
  }) : _onError = onError ?? Zone.current.handleUncaughtError {
    _cleaning = _allFolders().then<void>((_) {}, onError: (_) {}); // speaking tells of a failure
  }

  /// The folders of all speech makers that this run of the app has cleaned, by path. Once is
  /// enough, and only the first time is safe: later they hold what is in use.
  static final Map<String, Future<void>> _cleaned = <String, Future<void>>{};

  final String _voices;
  final Future<Directory> Function() _temporaryDirectory;
  final WorkerHandler<SpeechRequest, Duration> _engine;
  final Duration _speakTimeout;
  final Duration _closingTimeout;
  final void Function(Object error, StackTrace stackTrace) _onError;
  late final Future<void> _cleaning;

  Future<_Worker>? _worker;
  Future<Directory>? _folder;

  /// The workers that did not answer in time and are being ended.
  Future<void> _ending = Future<void>.value();
  int _files = 0;
  bool _closed = false;
  Future<void>? _closing;

  @override
  Future<SpokenAudio> speak(String text, {required int voice, required String language}) async {
    _checkOpen();
    final worker = await _runningWorker();
    final folder = await _ownFolder();
    // Closed meanwhile: the voices would be loaded after they were freed, and stay in memory.
    _checkOpen();
    final path = '${folder.path}/${_files++}.wav';
    final request = SpeakRequest(
      text: text,
      voice: voice,
      language: language,
      voices: _voices,
      path: path,
    );
    try {
      _makeFile(path);
      return SpokenAudio(
        path: path,
        length: await worker.request(request, timeout: _speakTimeout),
      );
    } on Object catch (error, stackTrace) {
      _takeFileAway(path);
      if (error is! TimeoutException) rethrow;
      _ending = (_ending, _step(() => _end(worker))).wait; // the next piece starts another
      Error.throwWithStackTrace(const SpeechException(SpeechProblem.noAnswer), stackTrace);
    }
  }

  /// Makes the file at [path], empty: the isolate writes only into a file that is there.
  void _makeFile(String path) {
    try {
      File(path).createSync(recursive: true); // the system may have emptied the temporary folder
    } on FileSystemException catch (error, stackTrace) {
      Error.throwWithStackTrace(_storageProblem(error), stackTrace);
    }
  }

  void _takeFileAway(String path) {
    try {
      File(path).deleteSync();
    } on PathNotFoundException {
      // It was not made, or the folder is gone.
    } on FileSystemException catch (error, stackTrace) {
      _onError(_storageProblem(error), stackTrace);
    }
  }

  void _checkOpen() {
    if (_closed) throw StateError('The speech maker is closed');
  }

  /// The isolate, started for the first piece, and again if it died or was too slow.
  Future<_Worker> _runningWorker() async {
    if (_worker case final running?) {
      final worker = await running;
      if (!worker.isClosed) return worker;
    }
    final starting = _worker = _startWorker();
    try {
      return await starting;
    } on Object {
      _worker = null;
      rethrow;
    }
  }

  /// Waits, but not for long, until the one before has given back its memory: with two engines at
  /// once a phone may end the app.
  Future<_Worker> _startWorker() async {
    await _ending;
    return IsolateWorker.spawn(_engine, debugName: 'speech');
  }

  /// The folder of this speech maker, made for the first piece, and again if that failed.
  Future<Directory> _ownFolder() async {
    try {
      return await (_folder ??= _makeFolder());
    } on Object {
      _folder = null;
      rethrow;
    }
  }

  Future<Directory> _makeFolder() async {
    final all = await _allFolders();
    return _guardStorage(() async => (await all.create(recursive: true)).createTemp());
  }

  /// Where every speech maker has its folder, without what earlier runs of the app left there.
  Future<Directory> _allFolders() async {
    final temporary = await _guardStorage(_temporaryDirectory);
    final all = Directory('${temporary.path}/narration');
    await (_cleaned[all.path] ??= _delete(all).onError<Object>(_onError));
    return all;
  }

  @override
  Future<void> close() => _closing ??= _close();

  Future<void> _close() async {
    _closed = true;
    await _ending; // a new worker waits for it too
    if (_worker case final running?) await _step(() async => _end(await running));
    await _step(() => _cleaning);
    if (_folder case final folder?) await _step(() async => _delete(await folder));
  }

  /// Has [worker] give back the engine's memory, which ending the isolate alone does not, and ends
  /// it.
  Future<void> _end(_Worker worker) async {
    if (worker.isClosed) return;
    final freed = worker.request(const FreeRequest())..ignore();
    // Killed in the middle of a piece it would keep the memory: it gets longer than this step.
    await worker.close(grace: _speakTimeout);
    await freed;
  }

  /// One step of closing: a failure is told, and does not keep the others from being done.
  Future<void> _step(Future<void> Function() step) async {
    try {
      await step().timeout(_closingTimeout);
    } on Object catch (error, stackTrace) {
      _onError(error, stackTrace);
    }
  }
}

typedef _Worker = IsolateWorker<SpeechRequest, Duration>;

/// Deletes [folder] with all that is in it. The system may have done it before.
Future<void> _delete(Directory folder) => _guardStorage(() async {
  try {
    await folder.delete(recursive: true);
  } on PathNotFoundException {
    // Gone already.
  }
});

/// Runs [work] on files; its failure comes without the path, which names the user.
Future<T> _guardStorage<T>(Future<T> Function() work) async {
  try {
    return await work();
  } on FileSystemException catch (error, stackTrace) {
    Error.throwWithStackTrace(_storageProblem(error), stackTrace);
  }
}

SpeechException _storageProblem(FileSystemException error) =>
    SpeechException(SpeechProblem.storage, osErrorCode: error.osError?.errorCode);

// Everything below runs on the isolate.

/// What the isolate of a [SpeechMaker] is asked for.
sealed class SpeechRequest {
  const SpeechRequest();
}

/// Speaks [text] into a file at [path]; the answer is its length.
final class SpeakRequest extends SpeechRequest {
  const SpeakRequest({
    required this.text,
    required this.voice,
    required this.language,
    required this.voices,
    required this.path,
  });

  final String text;
  final int voice;
  final String language;
  final String voices;
  final String path;

  /// Writes the sound file, unless it was taken away: then nobody waits for it any more, and nobody
  /// would delete it. An isolate that is speaking hears of that in no other way.
  void write(Uint8List bytes) {
    final file = File(path);
    if (!file.existsSync()) throw const SpeechException(SpeechProblem.storage);
    try {
      file.writeAsBytesSync(bytes);
    } on FileSystemException catch (error, stackTrace) {
      Error.throwWithStackTrace(_storageProblem(error), stackTrace);
    }
  }
}

/// Gives back the engine's memory.
final class FreeRequest extends SpeechRequest {
  const FreeRequest();
}

/// The engine of this isolate, from the first piece on.
sherpa.OfflineTts? _loaded;

Duration _answer(SpeechRequest request) {
  switch (request) {
    case SpeakRequest():
      return _speak(_loaded ??= _load(request.voices), request);
    case FreeRequest():
      _loaded?.free();
      _loaded = null;
      return Duration.zero;
  }
}

sherpa.OfflineTts _load(String voices) {
  // The engine ends the whole app over a file that is cut short.
  for (final file in voiceFiles) {
    final onDevice = File('$voices/${file.name}');
    if (!onDevice.existsSync() || onDevice.lengthSync() != file.bytes) {
      throw const SpeechException(SpeechProblem.voices);
    }
  }
  sherpa.initBindings();
  try {
    return sherpa.OfflineTts(
      sherpa.OfflineTtsConfig(
        model: sherpa.OfflineTtsModelConfig(
          supertonic: sherpa.OfflineTtsSupertonicModelConfig(
            durationPredictor: '$voices/duration_predictor.int8.onnx',
            textEncoder: '$voices/text_encoder.int8.onnx',
            vectorEstimator: '$voices/vector_estimator.int8.onnx',
            vocoder: '$voices/vocoder.int8.onnx',
            ttsJson: '$voices/tts.json',
            unicodeIndexer: '$voices/unicode_indexer.bin',
            voiceStyle: '$voices/voice.bin',
          ),
          numThreads: 2,
          debug: false, // prints the text otherwise
        ),
      ),
    );
  } on Exception catch (_, stackTrace) {
    Error.throwWithStackTrace(const SpeechException(SpeechProblem.voices), stackTrace);
  }
}

Duration _speak(sherpa.OfflineTts engine, SpeakRequest request) {
  final audio = engine.generateWithConfig(
    text: request.text,
    config: sherpa.OfflineTtsGenerationConfig(
      sid: request.voice,
      numSteps: 5,
      extra: <String, Object>{'lang': request.language},
    ),
  );
  // The engine does not throw when it fails.
  if (audio.samples.isEmpty || audio.sampleRate <= 0) {
    throw const SpeechException(SpeechProblem.noSound);
  }
  request.write(_wavBytes(audio.samples, audio.sampleRate));
  return Duration(
    microseconds: audio.samples.length * Duration.microsecondsPerSecond ~/ audio.sampleRate,
  );
}

/// [samples] from -1 to 1 as a WAV file: one channel, 16 bits.
Uint8List _wavBytes(Float32List samples, int sampleRate) {
  const headerBytes = 44;
  final dataBytes = samples.length * 2;
  final bytes = Uint8List(headerBytes + dataBytes);
  final data = ByteData.sublistView(bytes);
  bytes
    ..setAll(0, 'RIFF'.codeUnits)
    ..setAll(8, 'WAVEfmt '.codeUnits)
    ..setAll(36, 'data'.codeUnits);
  data
    ..setUint32(4, headerBytes - 8 + dataBytes, Endian.little)
    ..setUint32(16, 16, Endian.little) // the size of what follows, up to 'data'
    ..setUint16(20, 1, Endian.little) // PCM
    ..setUint16(22, 1, Endian.little) // one channel
    ..setUint32(24, sampleRate, Endian.little)
    ..setUint32(28, sampleRate * 2, Endian.little) // bytes a second
    ..setUint16(32, 2, Endian.little) // bytes a sample
    ..setUint16(34, 16, Endian.little) // bits a sample
    ..setUint32(40, dataBytes, Endian.little);
  for (var i = 0; i < samples.length; i++) {
    final sample = (samples[i] * 32767).round().clamp(-32768, 32767);
    data.setInt16(headerBytes + i * 2, sample, Endian.little);
  }
  return bytes;
}
