import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:just_audio/just_audio.dart';

/// A player whose commands take as long as the test wants.
class FakeAudioPlayer extends Fake implements AudioPlayer {
  FakeAudioPlayer() {
    hold.complete();
  }

  final StreamController<PlayerEvent> _events = StreamController<PlayerEvent>.broadcast(sync: true);
  final StreamController<PlayerException> _errors = StreamController<PlayerException>.broadcast();
  final List<AudioSource> _sources = <AudioSource>[];

  /// What every change of the playlist or the speed waits for.
  Completer<void> hold = Completer<void>();

  /// What taking a file out waits for.
  Completer<void> holdRemoval = Completer<void>()..complete();

  /// What a new playlist fails with.
  Error? broken;

  /// Where the player really is. It tells that when its speed is set or the playlist is changed.
  Duration reached = Duration.zero;

  /// Where `just_audio` takes it to be: it adds the time since the last event to what that told. It
  /// tells this one with every command of its own.
  @override
  Duration get position => playing && playbackEvent.processingState == ProcessingState.ready
      ? playbackEvent.updatePosition + const Duration(milliseconds: 500)
      : playbackEvent.updatePosition;

  @override
  double speed = 1;

  /// How often it was told to start by setting its speed.
  int starts = 0;

  /// How often files were taken out of the end of the playlist, or none.
  int changes = 0;

  /// How many files waited behind the one that sounds, at every change of the playlist.
  final List<int> waitingAtChanges = <int>[];

  int get _waiting => _sources.length - 1 - (playbackEvent.currentIndex ?? 0);

  bool get isAtLast => _waiting == 0;

  /// Whether it then tells where it is, as it does on Apple systems.
  bool answers = true;

  /// The position in an event that was on its way when the player was asked.
  Duration? stale;

  /// Whether it then loads for a moment.
  bool buffersWhenStarted = false;

  /// Whether a new playlist is over at once, without a length.
  bool loadsAsCompleted = false;

  /// The files that a new playlist may not begin with.
  final Set<String> gone = <String>{};

  @override
  PlaybackEvent playbackEvent = PlaybackEvent();

  @override
  bool playing = false;

  List<String> get files => [
    for (final source in _sources) (source as UriAudioSource).uri.toFilePath(),
  ];

  @override
  Stream<PlayerEvent> get playerEventStream => _events.stream;

  @override
  Stream<PlayerException> get errorStream => _errors.stream;

  void become(
    ProcessingState state,
    int index, {
    Duration? duration = const Duration(seconds: 5),
    Duration position = Duration.zero,
  }) {
    playbackEvent = PlaybackEvent(
      processingState: state,
      currentIndex: index,
      duration: duration,
      updatePosition: position,
    );
    _events.add(PlayerEvent(playbackEvent: playbackEvent, playing: playing));
  }

  /// The file at [index] cannot be played: the player stops there until it is given a new playlist.
  /// On Apple systems it forgets its place when the playlist is changed after that ([thenAt]).
  void refuse(int index, {int? thenAt}) {
    become(ProcessingState.idle, index);
    _errors.add(PlayerException(0, 'secret path', index));
    if (thenAt != null) become(ProcessingState.idle, thenAt);
  }

  /// Tells of a file it no longer has, while another one plays.
  void refuseLate(int index) => _errors.add(PlayerException(0, 'secret path', index));

  /// The file that plays ends, and the player does not see the ones after it.
  void complete() => become(ProcessingState.completed, playbackEvent.currentIndex ?? 0);

  @override
  Future<Duration?> setAudioSources(
    List<AudioSource> audioSources, {
    bool preload = true,
    int? initialIndex,
    Duration? initialPosition,
    ShuffleOrder? shuffleOrder,
  }) async {
    await hold.future;
    // Thrown as the player throws it: neither a refused file nor an exception of ours.
    if (broken case final error?) throw error;
    if (gone.contains((audioSources.first as UriAudioSource).uri.toFilePath())) {
      become(ProcessingState.idle, 0);
      throw PlayerException(0, 'secret path', 0);
    }
    _sources
      ..clear()
      ..addAll(audioSources);
    if (loadsAsCompleted) {
      become(ProcessingState.completed, 0, duration: null);
    } else {
      become(ProcessingState.ready, 0);
    }
    return null;
  }

  @override
  Future<void> addAudioSource(AudioSource audioSource) async {
    await hold.future;
    waitingAtChanges.add(_waiting);
    _sources.add(audioSource);
  }

  @override
  Future<void> removeAudioSourceAt(int index) async {
    await holdRemoval.future;
    waitingAtChanges.add(_waiting);
    _sources.removeAt(index);
    if (playbackEvent case PlaybackEvent(:final processingState, :final currentIndex?)
        when currentIndex > index) {
      become(processingState, currentIndex - 1);
    }
  }

  @override
  Future<void> removeAudioSourceRange(int start, int end) async {
    await hold.future;
    changes++;
    waitingAtChanges.add(_waiting);
    _sources.removeRange(start, end);
    _tell(reached);
  }

  /// Tells what it told last, with another [position].
  void _tell(Duration position, {DateTime? at}) {
    playbackEvent = playbackEvent.copyWith(
      updatePosition: position,
      updateTime: at ?? DateTime.now(),
    );
    _events.add(PlayerEvent(playbackEvent: playbackEvent, playing: playing));
  }

  @override
  Future<void> play() async => interrupt(playing: true);

  @override
  Future<void> pause() async => interrupt(playing: false);

  /// A call comes, or is over. `just_audio` pauses and plays by the same means.
  void interrupt({required bool playing}) {
    if (playing == this.playing) return;
    final madeUp = position;
    this.playing = playing;
    _tell(madeUp);
  }

  @override
  Future<void> setSpeed(double speed) async {
    starts++;
    _tell(position);
    if (stale case final position?) {
      _tell(position, at: DateTime.now().subtract(const Duration(milliseconds: 20)));
    }
    await hold.future;
    if (answers && playing) _tell(reached);
    if (!buffersWhenStarted) return;
    scheduleMicrotask(() {
      become(ProcessingState.buffering, 0);
      scheduleMicrotask(() => scheduleMicrotask(() => become(ProcessingState.ready, 0)));
    });
  }

  @override
  Future<void> dispose() => (_events.close(), _errors.close()).wait;
}
