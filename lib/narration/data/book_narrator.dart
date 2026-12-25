import 'dart:async';
import 'dart:io';

import 'package:anyaudiobook/narration/data/audio_output.dart';
import 'package:anyaudiobook/narration/data/speech_maker.dart';
import 'package:anyaudiobook/narration/data/work_activity.dart';
import 'package:book_reader/book_reader.dart';
import 'package:meta/meta.dart';

/// Reads a book aloud, sentence by sentence.
///
/// Every command returns at once: the sentences are made behind it, so no button waits for one.
abstract interface class IBookNarrator {
  /// The folder of the voices; `null` when there are none on the device: then [play] does nothing.
  void useVoices(String? directory);

  NarrationState get state;

  /// Every new [state].
  Stream<NarrationState> get states;

  /// How long a sentence turned out, for better estimates of the time.
  Stream<(int sentence, Duration length)> get lengths;

  /// Takes a book and stands [at] a sentence of it, paused. Nothing is made before [play] or a jump.
  void open({
    required List<String> sentences,
    required int at,
    required int voice,
    required String language,
    required double speed,
  });

  /// Goes on where it stands; from the top after [NarrationStatus.finished]. While playing already it
  /// only takes back [pauseAfterSentence].
  void play();

  void pause();

  /// Goes to [sentence], or to the nearest one in the book: plays on if it was playing, stays paused
  /// if it was paused. Silent at once; the sentence is heard a moment later, in case another jump
  /// follows.
  void jumpTo(int sentence);

  /// Says the current sentence again in another [voice].
  void setVoice(int voice);

  /// Says the current sentence again in another [language].
  void setLanguage(String language);

  void setSpeed(double speed);

  /// Has the sentence of the [state] read to its end, whether or not it sounds yet, and then pauses at
  /// the next one, or is [NarrationStatus.finished] after the last. A sentence that cannot be spoken
  /// counts as read. While paused this does nothing.
  ///
  /// It holds through a call, another voice, language, speed or folder of voices. [play], [pause],
  /// [jumpTo] and [open] forget it.
  void pauseAfterSentence();

  /// Ends the sound and the streams and deletes what was made. Always completes, and no command does
  /// anything after it. The audio output stays with whoever made it.
  Future<void> close();
}

enum NarrationStatus {
  paused,

  /// Asked to play, and the sentence is not ready yet.
  preparing,
  playing,

  /// The last sentence is over.
  finished,

  /// Three sentences in a row could not be made or played. Playing tries them again.
  failed,
}

/// Where the voice stands, and what it does.
@immutable
final class NarrationState {
  const NarrationState({required this.sentence, required this.status});

  final int sentence;
  final NarrationStatus status;

  @override
  bool operator ==(Object other) =>
      other is NarrationState && other.sentence == sentence && other.status == status;

  @override
  int get hashCode => Object.hash(sentence, status);

  @override
  String toString() => 'NarrationState{sentence: $sentence, status: ${status.name}}';
}

/// How much is kept ready after the sentence that sounds: at least so many sentences, and so long.
const int _sentencesAhead = 3;
const Duration _timeAhead = Duration(seconds: 30);

/// Which made sentences stay around the current one, for a step back or a jump.
const int _keptBehind = 5;
const int _keptAhead = 20;

/// So many sentences in a row that cannot be made or played end the playing.
const int _failuresToStop = 3;

/// So long after the last jump nothing sounds: of quick taps on "next" only the last is heard.
@visibleForTesting
const Duration quietAfterJump = Duration(milliseconds: 300);

/// Makes sentences one at a time, a few ahead of the voice, and gives them to the audio output.
///
/// Every jump and every change of voice starts a new run. What an older run asked for cannot be
/// stopped halfway, so its result is thrown away when it comes.
final class BookNarrator implements IBookNarrator {
  /// [onError] is told why a sentence was skipped or the sound failed; the zone, when not given.
  BookNarrator({
    required this._output,
    required ISpeechMaker Function(String voices) speechMaker,
    required this._activity,
    void Function(Object error, StackTrace stackTrace)? onError,
  }) : _newSpeechMaker = speechMaker,
       _onError = onError ?? Zone.current.handleUncaughtError {
    _subscriptions = <StreamSubscription<void>>[
      _output.started.listen(_onStarted),
      _output.ranDry.listen((_) => _onRanDry()),
      _output.playing.listen(_onPlaying),
      _output.stuckAt.listen(_onStuck),
    ];
  }

  final IAudioOutput _output;
  final ISpeechMaker Function(String voices) _newSpeechMaker;
  final IWorkActivity _activity;
  final void Function(Object error, StackTrace stackTrace) _onError;
  late final List<StreamSubscription<void>> _subscriptions;

  final StreamController<NarrationState> _states = StreamController<NarrationState>.broadcast();
  final StreamController<(int, Duration)> _lengths = StreamController<(int, Duration)>.broadcast();

  String? _voices;
  ISpeechMaker? _maker;
  List<String> _sentences = const <String>[];
  int _voice = 0;
  String _language = 'na';
  NarrationState _state = const NarrationState(sentence: 0, status: NarrationStatus.paused);

  /// What is made, by sentence.
  final Map<int, _Speech> _speeches = <int, _Speech>{};

  /// Whether a piece is being made. Outlives a run: the voices do one thing at a time.
  bool _making = false;

  /// Whether the listener wants to hear it.
  bool _wanted = false;

  /// Whether the current sentence is made even while paused.
  bool _prepares = false;

  /// Whether [pauseAfterSentence] is to be done after the sentence of the state.
  bool _pausesAfterSentence = false;

  /// Runs for [quietAfterJump]: the output is given nothing meanwhile.
  Timer? _quiet;
  bool _atWork = false;
  Future<void>? _closing;

  // From here on: this run only.
  int _run = 0;

  /// The piece to give to the output next: a sentence, and how many of its pieces it has had.
  int _nextSentence = 0;
  int _nextPiece = 0;

  /// Whether the output has nothing left to sound.
  bool _dry = true;

  /// How often the output is dropping what it was given too much. What it has begun meanwhile it
  /// tells before that is done: until then it is given nothing, or that would be heard twice.
  int _drops = 0;

  bool _heardAny = false;

  /// The sentences that could not be made, or not be played.
  final Set<int> _skipped = <int>{};

  /// What the output has been given since it last had nothing.
  final Set<SpokenAudio> _given = Set<SpokenAudio>.identity();

  /// The sentences of it that have not started yet.
  final Set<int> _unheard = <int>{};

  @override
  NarrationState get state => _state;

  @override
  Stream<NarrationState> get states => _states.stream;

  @override
  Stream<(int, Duration)> get lengths => _lengths.stream;

  @override
  void useVoices(String? directory) {
    if (_closing != null || directory == _voices) return;
    _voices = directory;
    if (_maker case final maker?) _look(maker.close());
    _maker = directory == null ? null : _newSpeechMaker(directory);
    if (directory == null) {
      _wanted = false;
      _pausesAfterSentence = false;
      _look(_output.pause());
    }
    _startOver();
  }

  @override
  void open({
    required List<String> sentences,
    required int at,
    required int voice,
    required String language,
    required double speed,
  }) {
    if (_closing != null) return;
    _sentences = List<String>.of(sentences);
    _voice = voice;
    _language = language;
    _wanted = false;
    _prepares = false;
    _look(_output.pause());
    _look(_output.setSpeed(speed));
    _endQuiet();
    final sentence = _inBook(at);
    _newRun(sentence);
    _deleteSpeeches();
    _show(sentence, NarrationStatus.paused);
    _goOn();
  }

  @override
  void play() {
    if (_closing != null) return;
    _pausesAfterSentence = false;
    if (_wanted) return _goOn();
    if (!_canPlay) return;
    final again = _state.status == NarrationStatus.finished;
    final sentence = again ? 0 : _state.sentence;
    if (again || _state.status == NarrationStatus.failed) {
      _newRun(sentence);
      _dropFarSpeeches(sentence);
    }
    // Whoever plays has arrived: what is ready need not wait.
    _endQuiet();
    _give();
    _look(_output.play());
    _resume(sentence);
  }

  bool get _canPlay => _maker != null && _sentences.isNotEmpty;

  /// Shows [sentence] playing in an output that plays already.
  void _resume(int sentence) {
    _wanted = true;
    _prepares = true;
    _show(sentence, _dry ? NarrationStatus.preparing : NarrationStatus.playing);
    _goOn();
  }

  @override
  void pause() {
    if (_closing != null) return;
    _pausesAfterSentence = false;
    // Even when paused: a call may have done that, and its end would play on.
    _look(_output.pause());
    if (_wanted) _hold();
  }

  /// Shows the pause of an output that is paused already.
  void _hold() {
    _wanted = false;
    _show(_state.sentence, NarrationStatus.paused);
    _goOn();
  }

  @override
  void jumpTo(int sentence) {
    if (_closing != null) return;
    final target = _inBook(sentence);
    _endQuiet();
    _quiet = Timer(quietAfterJump, () {
      _quiet = null;
      _goOn();
    });
    _newRun(target);
    _dropFarSpeeches(target);
    _prepares = true;
    _show(target, _wanted ? NarrationStatus.preparing : NarrationStatus.paused);
    _goOn();
  }

  void _endQuiet() {
    _quiet?.cancel();
    _quiet = null;
  }

  int _inBook(int sentence) => _sentences.isEmpty ? 0 : sentence.clamp(0, _sentences.length - 1);

  @override
  void setVoice(int voice) {
    if (_closing != null || voice == _voice) return;
    _voice = voice;
    _startOver();
  }

  @override
  void setLanguage(String language) {
    if (_closing != null || language == _language) return;
    _language = language;
    _startOver();
  }

  @override
  void setSpeed(double speed) {
    if (_closing == null) _look(_output.setSpeed(speed));
  }

  @override
  void pauseAfterSentence() {
    if (_closing != null || !_wanted || _pausesAfterSentence) return;
    _pausesAfterSentence = true;
    final sentence = _state.sentence;
    if (_nextSentence <= sentence) return; // nothing after it was given
    _nextSentence = sentence + 1;
    _nextPiece = 0;
    _unheard.removeWhere((unheard) => unheard != sentence);
    _look(_drop());
  }

  /// Has the output drop what comes after the sentence it is at.
  Future<void> _drop() async {
    final run = _run;
    _drops++;
    try {
      await _output.dropAfterCurrent();
    } finally {
      if (run == _run) {
        _drops--;
        _goOn();
      }
    }
  }

  @override
  Future<void> close() => _closing ??= _close();

  Future<void> _close() async {
    final maker = _maker;
    _maker = null;
    _wanted = false;
    _endQuiet();
    for (final subscription in _subscriptions) {
      _look(subscription.cancel());
    }
    _look(_output.pause());
    _newRun(_state.sentence);
    _deleteSpeeches();
    _goOn(); // lets the system know that the work is over
    await (_states.close(), _lengths.close()).wait;
    try {
      await maker?.close();
    } on Object catch (error, stackTrace) {
      _onError(error, stackTrace);
    }
  }

  /// The voice, the language or the folder has changed: nothing made before is of use.
  void _startOver() {
    final pausesAfterSentence = _pausesAfterSentence;
    _newRun(_state.sentence);
    _pausesAfterSentence = pausesAfterSentence;
    _deleteSpeeches();
    if (_state.status != NarrationStatus.finished) {
      _show(_state.sentence, _wanted ? NarrationStatus.preparing : NarrationStatus.paused);
    }
    _goOn();
  }

  void _newRun(int sentence) {
    _run++;
    _nextSentence = sentence;
    _nextPiece = 0;
    _dry = true;
    _heardAny = false;
    _pausesAfterSentence = false;
    _drops = 0;
    _skipped.clear();
    _given.clear();
    _unheard.clear();
    _look(_output.clear());
  }

  /// Gives the output what is ready and has the next piece made. Called after every change.
  void _goOn() {
    _give();
    final maker = _maker;
    if (maker != null && !_making) {
      if (_nextToMake() case final piece?) unawaited(_make(maker, piece));
    }
    final atWork = _making && _wanted;
    if (atWork == _atWork) return;
    _atWork = atWork;
    _look(atWork ? _activity.begin() : _activity.end());
  }

  /// Gives the output every ready piece in order, up to the first that is missing, or to so many
  /// skipped ones that the playing ends there.
  void _give() {
    if (_quiet != null || _drops > 0) return;
    while (_nextSentence < _sentences.length) {
      if (_pausesAfterSentence && _nextSentence > _state.sentence) return;
      if (_skippedBefore(_nextSentence) >= _failuresToStop) return;
      if (!_skipped.contains(_nextSentence)) {
        final speech = _speeches[_nextSentence];
        if (speech == null) return;
        if (_nextPiece == 0) _unheard.add(_nextSentence);
        for (; _nextPiece < speech.pieces.length; _nextPiece++) {
          unawaited(_add(_nextSentence, speech.pieces[_nextPiece]));
          _dry = false;
          if (_wanted) _show(_state.sentence, NarrationStatus.playing);
        }
        if (speech.rest != null) return;
      }
      _nextSentence++;
      _nextPiece = 0;
    }
  }

  Future<void> _add(int sentence, SpokenAudio audio) async {
    final run = _run;
    _given.add(audio);
    try {
      await _output.add(sentence, audio);
    } on SpeechException catch (error, stackTrace) {
      // The player refused this file and takes others.
      if (run != _run) return;
      _onError(error, stackTrace);
      if (_given.remove(audio) && _given.isEmpty) _onRanDry();
    } on Object catch (error, stackTrace) {
      if (run != _run) return;
      _onError(error, stackTrace);
      // It will never start: what was made is of no use, and playing makes it again.
      _newRun(_state.sentence);
      _deleteSpeeches();
      _stop(_state.sentence, _wanted ? NarrationStatus.failed : NarrationStatus.paused);
      _goOn();
    }
  }

  /// The next piece worth making: of the first sentence that is not whole.
  _Piece? _nextToMake() {
    var sentence = _nextSentence;
    // After a jump the output has not been given yet what is ready.
    while (_skippedBefore(sentence) < _failuresToStop &&
        (_skipped.contains(sentence) || (_speeches[sentence]?.isWhole ?? false))) {
      sentence++;
    }
    if (sentence >= _sentences.length || _skippedBefore(sentence) >= _failuresToStop) return null;
    if (sentence != _state.sentence &&
        (!_wanted || _pausesAfterSentence || _isEnoughAhead(sentence))) {
      return null;
    }
    if (!_wanted && !_prepares) return null;
    if (_speeches[sentence]?.rest case final rest?) return _Piece(sentence, rest, null);
    // Only when the listener is waiting: a sentence spoken whole sounds better.
    final (text, rest) = _wanted && _dry && sentence == _state.sentence
        ? shortBeginning(_sentences[sentence])
        : (_sentences[sentence], null);
    return _Piece(sentence, text, rest);
  }

  /// Whether what is ready before [end] will do for now.
  bool _isEnoughAhead(int end) {
    var sentences = 0;
    var time = Duration.zero;
    for (var i = _state.sentence + 1; i < end; i++) {
      if (_skipped.contains(i)) continue;
      sentences++;
      time += _speeches[i]?.length ?? Duration.zero;
    }
    return sentences >= _sentencesAhead && time >= _timeAhead;
  }

  Future<void> _make(ISpeechMaker maker, _Piece piece) async {
    final run = _run;
    final speech = _speeches[piece.sentence];
    _making = true;
    SpokenAudio? audio;
    try {
      audio = await maker.speak(piece.text, voice: _voice, language: _language);
    } on Object catch (error, stackTrace) {
      // Nobody waits for an older run, and its speech maker may be closed.
      if (run == _run) _onError(error, stackTrace);
    }
    _making = false;
    // The beginning may have been refused meanwhile: then its rest is of no use either.
    if (run != _run || !identical(speech, _speeches[piece.sentence])) {
      if (audio != null) _delete(audio);
    } else if (audio != null) {
      _keep(piece, audio);
    } else if (_wanted) {
      _skip(piece.sentence);
    } else {
      _prepares = false; // playing tries it again
    }
    _goOn();
  }

  void _keep(_Piece piece, SpokenAudio audio) {
    final speech = _speeches[piece.sentence] ??= _Speech();
    speech.pieces.add(audio);
    speech.rest = piece.rest;
    if (piece.rest != null) return;
    _lengths.add((piece.sentence, speech.length));
  }

  void _skip(int sentence) {
    _skipped.add(sentence);
    if (_dry) _moveOn(_state.sentence);
  }

  /// How many sentences in a row are skipped right before [sentence].
  int _skippedBefore(int sentence) {
    var first = sentence;
    while (_skipped.contains(first - 1)) {
      first--;
    }
    return sentence - first;
  }

  void _onStarted(int sentence) {
    _unheard.where((unheard) => unheard < sentence).toList().forEach(_refuse);
    _unheard.remove(sentence);
    final skipped = _skippedBefore(sentence);
    if (skipped >= _failuresToStop) {
      // Too many were refused at once to stop before this one.
      _newRun(sentence - skipped);
      _stop(sentence - skipped, NarrationStatus.failed);
      return _goOn();
    }
    if (_pausesAfterSentence && _skipped.contains(_state.sentence)) {
      // The one to pause after was refused, and this one began before the output could drop it.
      _newRun(sentence);
      _stop(sentence, NarrationStatus.paused);
      return _goOn();
    }
    _heardAny = true;
    if (sentence > _nextSentence || (sentence == _nextSentence && _nextPiece == 0)) {
      // It began before the output could drop it.
      _nextSentence = sentence + 1;
      _nextPiece = 0;
    }
    _show(sentence, _wanted ? NarrationStatus.playing : NarrationStatus.paused);
    _dropFarSpeeches(sentence);
    _goOn();
  }

  void _onRanDry() {
    _dry = true;
    _given.clear();
    // Everything given is over, even what never started: the player refused it.
    if (_wanted) {
      _unheard.toList().forEach(_refuse);
    } else if (_unheard.firstOrNull case final first?) {
      // Nobody waits for it: playing tries it again.
      _unheard
        ..forEach(_dropSpeech)
        ..clear();
      _nextSentence = first;
      _nextPiece = 0;
      _prepares = false;
    }
    _moveOn(_nextSentence);
    _goOn();
  }

  /// The player stood still from [sentence] on, though it was told as started: nothing of it was
  /// heard. What was made is kept, for playing tries it again.
  void _onStuck(int sentence) {
    _newRun(sentence);
    _stop(sentence, NarrationStatus.failed);
    _goOn();
  }

  /// The player did not take the sound of [sentence]: it counts as one that could not be made.
  void _refuse(int sentence) {
    _unheard.remove(sentence);
    _skipped.add(sentence);
    _dropSpeech(sentence);
    if (_nextSentence > sentence) return;
    _nextSentence = sentence + 1; // its rest was still to come
    _nextPiece = 0;
  }

  void _dropSpeech(int sentence) => _speeches.remove(sentence)?.pieces.forEach(_delete);

  /// Nothing sounds any more: stands at [sentence], or at the first after it that is not skipped,
  /// or ends.
  void _moveOn(int sentence) {
    var next = sentence;
    while (_skipped.contains(next)) {
      next++;
    }
    final skipped = _skippedBefore(next);
    final atEnd = next >= _sentences.length;
    final heardNothing = atEnd && !_heardAny && skipped > 0 && !_pausesAfterSentence;
    if (heardNothing || skipped >= _failuresToStop) {
      _stop(next - skipped, NarrationStatus.failed);
    } else if (atEnd) {
      _stop(_sentences.length - 1, NarrationStatus.finished);
    } else if (_pausesAfterSentence && next != _state.sentence) {
      _stop(next, NarrationStatus.paused);
    } else {
      _show(next, _wanted ? NarrationStatus.preparing : NarrationStatus.paused);
    }
  }

  void _stop(int sentence, NarrationStatus status) {
    _wanted = false;
    _prepares = false;
    _pausesAfterSentence = false;
    _look(_output.pause());
    _show(sentence, status);
  }

  /// A call, headphones pulled out, or the end of the call.
  void _onPlaying(bool playing) {
    if (playing == _wanted) return;
    if (!playing) {
      _hold();
    } else if (_state.status == NarrationStatus.paused && _canPlay) {
      _resume(_state.sentence);
    } else {
      _look(_output.pause());
    }
  }

  void _show(int sentence, NarrationStatus status) {
    final state = NarrationState(sentence: sentence, status: status);
    if (state == _state) return;
    _state = state;
    _states.add(state);
  }

  /// Deletes what is out of reach of [current].
  void _dropFarSpeeches(int current) => _speeches.removeWhere((sentence, speech) {
    final near =
        sentence >= current - _keptBehind &&
        // What the output has been given stays, however far.
        (sentence < _nextSentence || sentence <= current + _keptAhead);
    if (!near) speech.pieces.forEach(_delete);
    return !near;
  });

  void _deleteSpeeches() {
    for (final speech in _speeches.values) {
      speech.pieces.forEach(_delete);
    }
    _speeches.clear();
  }

  void _delete(SpokenAudio audio) {
    try {
      File(audio.path).deleteSync();
    } on PathNotFoundException {
      // The system may empty the temporary folder.
    } on FileSystemException catch (error, stackTrace) {
      // The path names the user: only the code goes on.
      _onError(
        SpeechException(SpeechProblem.storage, osErrorCode: error.osError?.errorCode),
        stackTrace,
      );
    }
  }

  /// Lets [work] go on by itself, and tells of its failure.
  void _look(Future<void> work) => unawaited(work.onError<Object>(_onError));
}

/// The sound of one sentence.
final class _Speech {
  /// One piece, or the short beginning and the rest.
  final List<SpokenAudio> pieces = <SpokenAudio>[];

  /// The text that is still to be made.
  String? rest;

  bool get isWhole => rest == null;

  Duration get length => pieces.fold(Duration.zero, (sum, piece) => sum + piece.length);
}

/// A piece of text to make: a whole sentence, its beginning (with the [rest]), or that rest.
final class _Piece {
  const _Piece(this.sentence, this.text, this.rest);

  final int sentence;
  final String text;
  final String? rest;
}
