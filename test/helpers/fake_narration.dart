import 'dart:async';
import 'dart:io';

import 'package:anyaudiobook/narration/data/audio_output.dart';
import 'package:anyaudiobook/narration/data/speech_maker.dart';
import 'package:anyaudiobook/narration/data/work_activity.dart';

/// Speaks when the test says so. The files are real, so that a test sees which are left.
class FakeSpeechMaker implements ISpeechMaker {
  FakeSpeechMaker(this.voices, this.folder);

  final String voices;
  final Directory folder;

  /// Everything asked for, in order.
  final List<({String text, int voice, String language})> asked = [];
  bool closed = false;

  /// What [close] fails with.
  Exception? closeError;

  final List<Completer<SpokenAudio>> _waiting = <Completer<SpokenAudio>>[];
  static int _files = 0;

  List<String> get texts => [for (final request in asked) request.text];

  /// How many pieces are being made.
  int get busy => _waiting.length;

  @override
  Future<SpokenAudio> speak(String text, {required int voice, required String language}) {
    asked.add((text: text, voice: voice, language: language));
    final completer = Completer<SpokenAudio>();
    _waiting.add(completer);
    return completer.future;
  }

  void finish([Duration length = const Duration(seconds: 10)]) {
    final file = File('${folder.path}/${_files++}.wav')..createSync();
    _waiting.removeAt(0).complete(SpokenAudio(path: file.path, length: length));
  }

  void fail() => _waiting.removeAt(0).completeError(const SpeechException(SpeechProblem.noSound));

  @override
  Future<void> close() async {
    closed = true;
    if (closeError case final error?) throw error;
  }
}

/// Plays without sound: a sentence ends when the test says so.
class FakeAudioOutput implements IAudioOutput {
  final StreamController<int> _started = StreamController<int>.broadcast(sync: true);
  final StreamController<void> _ranDry = StreamController<void>.broadcast(sync: true);
  final StreamController<bool> _playing = StreamController<bool>.broadcast(sync: true);
  final StreamController<int> _stuckAt = StreamController<int>.broadcast(sync: true);

  /// The sentences given and not yet ended, the sounding one first.
  final List<int> queue = <int>[];

  /// Every sentence that sounded, in order.
  final List<int> heard = <int>[];
  bool isPlaying = false;
  double speed = 1;
  int clears = 0;
  int pauses = 0;

  /// What [add] fails with. A [SpeechException] is a refused file: with nothing else to sound, the
  /// output has run dry too.
  Exception? addError;

  /// The sentences whose files the player does not take when their turn comes: they never start.
  final Set<int> refused = <int>{};

  /// So long the player needs before a sentence sounds in the silence.
  Duration timeToStart = Duration.zero;
  Timer? _starting;
  int? _last;

  @override
  Stream<int> get started => _started.stream;

  @override
  Stream<void> get ranDry => _ranDry.stream;

  @override
  Stream<bool> get playing => _playing.stream;

  @override
  Stream<int> get stuckAt => _stuckAt.stream;

  bool get isListenedTo =>
      _started.hasListener || _ranDry.hasListener || _playing.hasListener || _stuckAt.hasListener;

  @override
  Future<void> add(int sentence, SpokenAudio audio) async {
    await null; // never from within the call
    if (addError case final error?) {
      if (error is SpeechException && queue.isEmpty) _ranDry.add(null);
      throw error;
    }
    queue.add(sentence);
    _start();
  }

  @override
  Future<void> clear() async {
    clears++;
    queue.clear();
    _last = null;
    _endStart();
  }

  @override
  Future<void> dropAfterCurrent() async {
    await null; // after what was added before
    final current = queue.firstOrNull;
    queue.removeWhere((sentence) => sentence != current);
  }

  @override
  Future<void> play() async {
    isPlaying = true;
    _start();
  }

  @override
  Future<void> pause() async {
    pauses++;
    isPlaying = false;
    _endStart();
  }

  @override
  Future<void> setSpeed(double speed) async => this.speed = speed;

  void _start() {
    if (!isPlaying || queue.firstOrNull == _last) return; // it sounds already, or there is nothing
    if (timeToStart == Duration.zero) return scheduleMicrotask(_sound);
    _starting ??= Timer(timeToStart, () {
      _starting = null;
      _sound();
    });
  }

  void _endStart() {
    _starting?.cancel();
    _starting = null;
  }

  void _sound() {
    if (!isPlaying || queue.isEmpty) return;
    queue.removeWhere(refused.contains);
    if (queue.isEmpty) return _ranDry.add(null);
    if (queue.first == _last) return;
    _last = queue.first;
    heard.add(queue.first);
    _started.add(queue.first);
  }

  /// The piece that sounds has ended.
  void end() {
    queue.removeAt(0);
    if (queue.isEmpty) {
      _ranDry.add(null);
    } else {
      _sound();
    }
  }

  /// The player did not move at the last files, from [sentence] on.
  void getStuck(int sentence) {
    isPlaying = false;
    queue.clear();
    _last = null;
    _stuckAt.add(sentence);
  }

  /// [sentence] had begun by the time the rest of the queue was dropped.
  void dropsTooLate(int sentence) {
    queue
      ..clear()
      ..add(sentence);
    _sound();
  }

  /// A call comes, or headphones are pulled out (`false`), or the call is over.
  void interrupt({required bool playing}) {
    isPlaying = playing;
    _playing.add(playing);
    playing ? _start() : _endStart();
  }
}

class FakeWorkActivity implements IWorkActivity {
  bool held = false;

  @override
  Future<void> begin() async => held = true;

  @override
  Future<void> end() async => held = false;
}
