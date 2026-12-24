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

  /// Gives back the memory the voices take and deletes the files that are left. Waits for the
  /// piece that is being spoken: it cannot be stopped halfway.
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
  /// Takes the folder with the [voiceFiles]. Files go into a folder of its own in the temporary one;
  /// what an earlier speech maker left there is deleted now.
  SpeechMaker(this._voices, {this._temporaryDirectory = getTemporaryDirectory}) {
    _folder = _makeFolder()..ignore(); // speaking tells of a failure
  }

  final String _voices;
  final Future<Directory> Function() _temporaryDirectory;
  late final Future<Directory> _folder;
  Future<IsolateWorker<_Request, Duration>>? _worker;
  int _files = 0;
  bool _closed = false;

  @override
  Future<SpokenAudio> speak(String text, {required int voice, required String language}) async {
    if (_closed) throw StateError('The speech maker is closed');
    final worker = await _runningWorker();
    final path = '${(await _folder).path}/${_files++}.wav';
    final length = await worker.request(
      _Speak(text: text, voice: voice, language: language, voices: _voices, path: path),
    );
    return SpokenAudio(path: path, length: length);
  }

  /// The isolate, started for the first piece, and again if it died.
  Future<IsolateWorker<_Request, Duration>> _runningWorker() async {
    if (_worker case final running?) {
      final worker = await running;
      if (!worker.isClosed) return worker;
    }
    final starting = _worker = IsolateWorker.spawn(_answer, debugName: 'speech');
    try {
      return await starting;
    } on Object {
      _worker = null;
      rethrow;
    }
  }

  @override
  Future<void> close() async {
    if (_closed) return;
    _closed = true;
    try {
      if (_worker case final running?) {
        final worker = await running;
        if (!worker.isClosed) {
          // Ending the isolate does not free the engine's memory.
          await worker.request(const _Free());
          await worker.close();
        }
      }
    } finally {
      await _guardStorage(() async => (await _folder).delete(recursive: true));
    }
  }

  Future<Directory> _makeFolder() => _guardStorage(() async {
    final all = Directory('${(await _temporaryDirectory()).path}/narration');
    try {
      await all.delete(recursive: true);
    } on PathNotFoundException {
      // Nothing was left.
    }
    await all.create(recursive: true);
    return all.createTemp();
  });
}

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

sealed class _Request {
  const _Request();
}

/// Speaks [text] into a file at [path]; the answer is its length.
final class _Speak extends _Request {
  const _Speak({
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
}

/// Gives back the engine's memory.
final class _Free extends _Request {
  const _Free();
}

/// The engine of this isolate, from the first piece on.
sherpa.OfflineTts? _engine;

Duration _answer(_Request request) {
  switch (request) {
    case _Speak():
      return _speak(_engine ??= _load(request.voices), request);
    case _Free():
      _engine?.free();
      _engine = null;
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

Duration _speak(sherpa.OfflineTts engine, _Speak request) {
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
  try {
    File(request.path)
      ..parent.createSync(recursive: true) // the system may have emptied the temporary folder
      ..writeAsBytesSync(_wavBytes(audio.samples, audio.sampleRate));
  } on FileSystemException catch (error, stackTrace) {
    Error.throwWithStackTrace(_storageProblem(error), stackTrace);
  }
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
