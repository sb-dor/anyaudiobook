import 'dart:async';
import 'dart:math';

import 'package:anyaudiobook/narration/data/speech_maker.dart';
import 'package:just_audio/just_audio.dart';

/// Sounds the sentences it is given, one after another.
///
/// The commands take effect in the order they are given, and none has to be waited for. The streams
/// are synchronous: no event arrives after a command that made it untrue.
abstract interface class IAudioOutput {
  /// The sentence that now sounds. Told once for a sentence that comes in two pieces.
  Stream<int> get started;

  /// The last of what was given has ended, or could not be played.
  Stream<void> get ranDry;

  /// Whether it plays, told only when something other than [play] and [pause] changed it: `false`
  /// for a call or unplugged headphones, `true` when the call is over.
  Stream<bool> get playing;

  /// Puts [audio] after everything given before; sentences come in the order of the book. May come
  /// twice for one [sentence]: its beginning, then the rest.
  Future<void> add(int sentence, SpokenAudio audio);

  /// Falls silent and drops everything given. What is added next sounds at once if [play] was the
  /// last word.
  Future<void> clear();

  /// Drops everything after the sentence that sounds.
  Future<void> dropAfterCurrent();

  Future<void> play();

  Future<void> pause();

  /// The pitch of the voice stays.
  Future<void> setSpeed(double speed);
}

/// So many heard files stay in the player.
const int _heardToKeep = 2;

/// Plays the sentences as one playlist of `just_audio`.
///
/// The player is never emptied: on macOS it kept the last file and played it again. It is paused,
/// and what comes next replaces the whole playlist.
final class AudioOutput implements IAudioOutput {
  /// [onError] is told when a file could not be played; the next one follows. The zone is told, when
  /// not given.
  AudioOutput({AudioPlayer? player, void Function(Object error, StackTrace stackTrace)? onError})
    : _player = player ?? AudioPlayer(),
      _onError = onError ?? Zone.current.handleUncaughtError {
    _subscriptions = <StreamSubscription<void>>[
      // Not at once: the player takes no command from within its own event.
      _player.playerEventStream.listen((_) => scheduleMicrotask(_look), onError: _onError),
      _player.errorStream.listen(_onPlayerError),
    ];
  }

  final AudioPlayer _player;
  final void Function(Object error, StackTrace stackTrace) _onError;
  late final List<StreamSubscription<void>> _subscriptions;

  final StreamController<int> _started = StreamController<int>.broadcast(sync: true);
  final StreamController<void> _ranDry = StreamController<void>.broadcast(sync: true);
  final StreamController<bool> _playing = StreamController<bool>.broadcast(sync: true);

  /// What was given since the last [clear].
  _Queue _queue = _Queue();

  /// The commands to the player, one after another.
  Future<void> _commands = Future<void>.value();

  /// Whether [play] was the last word.
  bool _wanted = false;

  /// Whether a call or something else paused the player against that word.
  bool _interrupted = false;

  /// What the player was last told, or did by itself: anything else is news.
  bool _expected = false;

  /// Whether the playlist is being changed: the player's index means nothing meanwhile.
  bool _changing = false;

  /// The first file that the player stopped over during that change.
  PlayerException? _failedMeanwhile;

  @override
  Stream<int> get started => _started.stream;

  @override
  Stream<void> get ranDry => _ranDry.stream;

  @override
  Stream<bool> get playing => _playing.stream;

  @override
  Future<void> add(int sentence, SpokenAudio audio) {
    final queue = _queue;
    queue.waiting++;
    return _enqueue(() async {
      queue.waiting--;
      if (queue != _queue) return;
      final piece = _Piece(sentence, AudioSource.file(audio.path));
      if (queue.isOver && queue.pieces.isNotEmpty) {
        queue.pieces.add(piece); // loaded with the others, right after this
      } else if (queue.isOver) {
        try {
          await _load(queue, <_Piece>[piece]);
        } on Object {
          _tellDry(queue);
          rethrow;
        }
      } else {
        queue.pieces.add(piece);
        await _change(() => _player.addAudioSource(piece.source));
        await _dropHeard(queue);
      }
    });
  }

  /// Takes one heard file out of the player. On macOS each file in it costs about 0.3 MB, and with
  /// 1000 of them adding one more held up the app for 0.4 seconds.
  ///
  /// One at a time: `just_audio` 0.10.6 on macOS and iOS loses its place when several are taken from
  /// before it.
  Future<void> _dropHeard(_Queue queue) async {
    final heard = _player.playbackEvent.currentIndex;
    if (queue != _queue || queue.isOver || heard == null || heard <= _heardToKeep) return;
    queue.pieces.removeAt(0);
    await _change(() => _player.removeAudioSourceAt(0), takenFromFront: 1);
  }

  @override
  Future<void> clear() {
    _queue = _Queue();
    return _pausePlayer();
  }

  @override
  Future<void> dropAfterCurrent() {
    final queue = _queue;
    return _enqueue(() async {
      if (queue != _queue) return;
      if (queue.isOver) {
        // The sentence has just ended. What is left waits to be loaded, right after this.
        queue.pieces.removeWhere((piece) => piece.sentence != queue.told);
        return;
      }
      final index = _player.playbackEvent.currentIndex;
      if (index == null || index >= queue.pieces.length) return;
      final sentence = queue.pieces[index].sentence;
      final end = queue.pieces.indexWhere((piece) => piece.sentence != sentence, index);
      if (end < 0) return;
      final length = queue.pieces.length;
      queue.pieces.removeRange(end, length);
      await _change(() => _player.removeAudioSourceRange(end, length));
    });
  }

  @override
  Future<void> play() {
    _wanted = true;
    _interrupted = false;
    return _enqueue(() async => _playPlayer());
  }

  @override
  Future<void> pause() {
    _wanted = false;
    _interrupted = false;
    return _pausePlayer();
  }

  @override
  Future<void> setSpeed(double speed) => _enqueue(() => _player.setSpeed(speed));

  /// Gives back the player. For whoever made the output, after the narrator is closed.
  Future<void> close() async {
    _queue = _Queue();
    _wanted = false;
    for (final subscription in _subscriptions) {
      unawaited(subscription.cancel());
    }
    await _enqueue(_player.dispose);
    await (_started.close(), _ranDry.close(), _playing.close()).wait;
  }

  Future<void> _enqueue(Future<void> Function() command) {
    final done = _commands.then((_) => command());
    _commands = done.onError<Object>((_, _) {}); // told to whoever gave the command
    return done;
  }

  /// Pauses at once, not after the commands before it. Those that follow wait for it.
  Future<void> _pausePlayer() {
    _expected = false;
    final paused = _player.pause()..ignore(); // told to whoever waits for the command
    return _enqueue(() => paused);
  }

  void _playPlayer() {
    if (!_wanted || _interrupted || _queue.isOver || _player.playing) return;
    _expected = true;
    // Completes only when the playing ends.
    unawaited(_player.play().onError<Object>(_onError));
  }

  /// Replaces the playlist with [pieces].
  Future<void> _load(_Queue queue, List<_Piece> pieces) async {
    queue
      ..pieces = pieces
      ..isOver = false;
    try {
      await _change(() => _player.setAudioSources([for (final piece in pieces) piece.source]));
    } on Object {
      queue
        ..pieces = <_Piece>[]
        ..isOver = true;
      rethrow;
    }
    _playPlayer();
  }

  /// Has [change] change the playlist. [takenFromFront] is how many files it takes from before the
  /// one that plays.
  Future<void> _change(Future<void> Function() change, {int takenFromFront = 0}) async {
    _changing = true;
    _failedMeanwhile = null;
    try {
      await change();
    } on PlayerException catch (_, stackTrace) {
      Error.throwWithStackTrace(const SpeechException(SpeechProblem.playback), stackTrace);
    } finally {
      _changing = false;
    }
    // Not the index the player has now: on macOS and iOS it goes back to 0 when a file is added to a
    // player that has stopped.
    if (_failedMeanwhile?.index case final index?
        when _player.playbackEvent.processingState == ProcessingState.idle) {
      _onRefused(max(0, index - takenFromFront));
    } else {
      _look();
    }
  }

  /// Looks at what the player does now, and tells what is new.
  void _look() {
    if (_player.playing != _expected) _onPlayerDecided(playing: _player.playing);
    final event = _player.playbackEvent;
    final queue = _queue;
    final index = event.currentIndex;
    if (_changing || queue.isOver || index == null || index >= queue.pieces.length) return;
    switch (event.processingState) {
      case ProcessingState.ready:
        final sentence = queue.pieces[index].sentence;
        // A file without length: on macOS and iOS the player sees only now that it cannot play it.
        if (event.duration == Duration.zero) return;
        // Not backwards either: when a file is added just as another ends, the player on macOS
        // goes back to the ended one for a moment.
        if (!_player.playing || sentence <= queue.told) return;
        queue.told = sentence;
        _started.add(sentence);
      case ProcessingState.completed:
        _goOnAfter(queue, index);
      case ProcessingState.idle || ProcessingState.loading || ProcessingState.buffering:
    }
  }

  /// The player stopped at [index]: goes on with what it was given too late to notice, or tells that
  /// there is nothing left.
  void _goOnAfter(_Queue queue, int index) {
    queue
      ..pieces = queue.pieces.sublist(index + 1)
      ..isOver = true;
    if (queue.pieces.isEmpty) return _tellDry(queue);
    unawaited(
      _enqueue(() async {
        while (queue == _queue && queue.isOver && queue.pieces.isNotEmpty) {
          final [_, ...others] = queue.pieces;
          try {
            await _load(queue, queue.pieces);
          } on SpeechException catch (error, stackTrace) {
            _onError(error, stackTrace);
            queue.pieces = others;
          }
        }
        _tellDry(queue);
      }).onError<Object>(_onError),
    );
  }

  void _tellDry(_Queue queue) {
    if (queue == _queue && queue.isOver && queue.waiting == 0) _ranDry.add(null);
  }

  void _onPlayerDecided({required bool playing}) {
    _expected = playing;
    if (!playing) {
      _interrupted = true;
      _playing.add(false);
      return;
    }
    // The call is over. The player goes on even if it was told to pause meanwhile.
    final goesOn = _wanted;
    if (!goesOn || _queue.isOver) unawaited(_pausePlayer().onError<Object>(_onError));
    if (!goesOn) return;
    _interrupted = false;
    _playing.add(true);
  }

  void _onPlayerError(PlayerException error) {
    if (_changing) {
      _failedMeanwhile ??= error;
    } else {
      _onRefused(error.index);
    }
  }

  /// The player could not play the file at [index], and does nothing more by itself.
  void _onRefused(int? index) {
    if (_queue.isOver || index == null || index >= _queue.pieces.length) return;
    _onError(const SpeechException(SpeechProblem.playback), StackTrace.current);
    _goOnAfter(_queue, index);
  }
}

/// What was given to the output between two [AudioOutput.clear].
final class _Queue {
  /// The player's playlist; when [isOver], what it has yet to be given again.
  List<_Piece> pieces = <_Piece>[];

  /// Whether the player has nothing of it to sound: before the first piece, and after the last.
  bool isOver = true;

  /// How many pieces the player has not been given yet.
  int waiting = 0;

  /// The last sentence that was told to have started.
  int told = -1;
}

final class _Piece {
  const _Piece(this.sentence, this.source);

  final int sentence;
  final AudioSource source;
}
