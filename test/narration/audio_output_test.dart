import 'dart:async';

import 'package:anyaudiobook/narration/data/audio_output.dart';
import 'package:anyaudiobook/narration/data/speech_maker.dart';
import 'package:fake_async/fake_async.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:just_audio/just_audio.dart';

/// What the real player does only now and then: `integration_test/audio_output_test.dart` has the
/// rest.
void main() {
  late _FakePlayer player;
  late AudioOutput output;
  late List<String> events;
  late List<Object> errors;

  void create() {
    player = _FakePlayer();
    errors = <Object>[];
    events = <String>[];
    output = AudioOutput(player: player, onError: (error, _) => errors.add(error));
    output.started.listen((sentence) => events.add('$sentence'));
    output.ranDry.listen((_) => events.add('dry'));
    output.playing.listen((playing) => events.add(playing ? 'goes on' : 'held'));
  }

  setUp(create);
  tearDown(() => output.close());

  void add(int sentence) =>
      unawaited(output.add(sentence, SpokenAudio(path: '/$sentence.wav', length: Duration.zero)));

  /// Plays 0, with 1 and 2 after it.
  Future<void> playThree() async {
    unawaited(output.play());
    [0, 1, 2].forEach(add);
    await pumpEventQueue();
    expect(events, ['0']);
    expect(player.files, ['/0.wav', '/1.wav', '/2.wav']);
  }

  test('a file refused while another is added: told, and the one after it follows', () async {
    await playThree();
    player.hold = Completer<void>();
    add(3);
    await pumpEventQueue();
    player.refuse(1);
    await pumpEventQueue();
    player.hold.complete();
    await pumpEventQueue();

    expect(errors, [
      isA<SpeechException>().having((e) => e.problem, 'problem', SpeechProblem.playback),
    ]);
    expect(events, ['0', '2']);
    expect(player.files, ['/2.wav', '/3.wav']);
  });

  test('the last file refused while the ones after it are dropped: dry', () async {
    await playThree();
    player.hold = Completer<void>();
    unawaited(output.dropAfterCurrent());
    await pumpEventQueue();
    player.refuse(0);
    await pumpEventQueue();
    player.hold.complete();
    await pumpEventQueue();

    expect(errors, hasLength(1));
    expect(events, ['0', 'dry']);
  });

  test('on Apple systems the place is lost with that file: nothing heard sounds again', () async {
    await playThree();
    await player.arrive(1);
    await player.arrive(2);
    add(3);
    await pumpEventQueue();
    player.hold = Completer<void>();
    add(4);
    await pumpEventQueue();
    player.refuse(3, thenAt: 0);
    await pumpEventQueue();
    player.hold.complete();
    await pumpEventQueue();

    expect(player.files, ['/4.wav']);
    expect(events, ['0', '1', '2', '4']);
    expect(errors, hasLength(1));
  });

  test('a file refused while a heard one is taken out: the one after it follows', () async {
    unawaited(output.play());
    [0, 1, 2, 3, 4].forEach(add);
    await pumpEventQueue();
    await player.arrive(1);
    await player.arrive(2);
    await player.arrive(3);
    player.holdRemoval = Completer<void>();
    add(5);
    await pumpEventQueue();
    player.refuse(4, thenAt: 0);
    await pumpEventQueue();
    player.holdRemoval.complete();
    await pumpEventQueue();

    expect(player.files, ['/5.wav']);
    expect(events, ['0', '1', '2', '3', '5']);
  });

  test('a file that the player comes to but cannot play has not started', () async {
    await playThree();
    await player.arrive(1, duration: Duration.zero);
    player.refuse(1);
    await pumpEventQueue();

    expect(events, ['0', '2']);
    expect(errors, hasLength(1));
  });

  test('a file refused at once: told by add, and nothing is left', () async {
    unawaited(output.play());
    player.gone.add('/0.wav');
    await expectLater(
      output.add(0, const SpokenAudio(path: '/0.wav', length: Duration.zero)),
      throwsA(isA<SpeechException>()),
    );
    expect(events, ['dry']);

    add(1);
    await pumpEventQueue();
    expect(events, ['dry', '1']);
  });

  test('two refused, and two that were being added: those are heard', () async {
    await playThree();
    player.hold = Completer<void>();
    [3, 4].forEach(add);
    await pumpEventQueue();
    player.gone.add('/2.wav');
    player.refuse(1);
    await pumpEventQueue();
    player.hold.complete();
    await pumpEventQueue();

    expect(events, ['0', '3']);
    expect(player.files, ['/3.wav', '/4.wav']);
    expect(errors, hasLength(2));
  });

  test('a file refused while everything is cleared is of no interest', () async {
    await playThree();
    player.hold = Completer<void>();
    add(3);
    await pumpEventQueue();
    player.refuse(1);
    unawaited(output.clear());
    player.hold.complete();
    await pumpEventQueue();

    expect(errors, isEmpty);
    expect(events, ['0']);
  });

  test('dropped just as the sentence ends: the ready ones are not heard, and it is dry', () async {
    await playThree();
    player.hold = Completer<void>();
    // Behind this one the drop has to wait, and the sentence ends before its turn.
    unawaited(output.setSpeed(2));
    unawaited(output.dropAfterCurrent());
    player.complete();
    await pumpEventQueue();
    player.hold.complete();
    await pumpEventQueue();

    expect(events, ['0', 'dry']);
  });

  test('dropped between the two pieces of a sentence: the second is still heard', () async {
    unawaited(output.play());
    [0, 0, 1].forEach(add);
    await pumpEventQueue();
    player.hold = Completer<void>();
    unawaited(output.setSpeed(2));
    unawaited(output.dropAfterCurrent());
    player.complete();
    await pumpEventQueue();
    player.hold.complete();
    await pumpEventQueue();

    expect(player.files, ['/0.wav']);
    expect(events, ['0']);
    player.complete();
    await pumpEventQueue();
    expect(events, ['0', 'dry']);
  });

  test('add that fails with something else than a refused file does not tell dry', () async {
    unawaited(output.play());
    player.broken = StateError('interrupted');
    await expectLater(
      output.add(0, const SpokenAudio(path: '/0.wav', length: Duration.zero)),
      throwsStateError,
    );

    expect(events, isEmpty);
  });

  test(
    'loading again fails with something else than a refused file: still dry in the end',
    () async {
      await playThree();
      player
        ..broken = StateError('interrupted')
        ..refuse(0);
      await pumpEventQueue();

      expect(errors, [isA<SpeechException>(), isStateError, isStateError]);
      expect(events, ['0', 'dry']);
    },
  );

  group('a player that stands still', () {
    /// In fake time, with 0 to 2 given and 0 begun at the position zero.
    void standing(
      String description,
      void Function(FakeAsync async) body, {
      TargetPlatform platform = TargetPlatform.macOS,
    }) {
      test(description, () {
        debugDefaultTargetPlatformOverride = platform;
        addTearDown(() => debugDefaultTargetPlatformOverride = null);
        fakeAsync((async) {
          create(); // what is made outside does not run on this time
          try {
            unawaited(output.play());
            [0, 1, 2].forEach(add);
            async.flushMicrotasks();
            expect(events, ['0']);
            body(async);
          } finally {
            unawaited(output.close());
            async.flushMicrotasks();
          }
          expect(async.pendingTimers, isEmpty);
        });
        create();
      });
    }

    const almost = Duration(milliseconds: 499);
    const moment = Duration(milliseconds: 1);
    const long = Duration(minutes: 1);

    standing('is started again after half a second, and then left alone', (async) {
      async.elapse(almost);
      expect(player.starts, 0);
      async.elapse(moment);
      expect(player.starts, 1);

      player.position = const Duration(milliseconds: 480);
      async.elapse(long);
      expect(player.starts, 2); // the second time it was seen to move
      expect(async.pendingTimers, isEmpty);
      expect(events, ['0']);
      expect(errors, isEmpty);
    });

    standing('does not help: the file counts as refused, and the next one follows', (async) {
      async.elapse(const Duration(milliseconds: 2499));
      expect(errors, isEmpty);
      async.elapse(moment);

      expect(player.starts, 5);
      expect(errors, [
        isA<SpeechException>().having((e) => e.problem, 'problem', SpeechProblem.playback),
      ]);
      expect(events, ['0', '1']);
      expect(player.files, ['/1.wav', '/2.wav']);
    });

    standing('starting it again makes it buffer for a moment: it is not tried forever', (async) {
      player.buffersWhenStarted = true;
      async.elapse(const Duration(seconds: 3));

      expect(errors, hasLength(1));
      expect(events, ['0', '1']);
    });

    standing('over three files in a row: held, instead of running through the book', (async) {
      async.elapse(long);

      expect(events, ['0', '1', '2', 'held']);
      expect(player.playing, isFalse);
      expect(async.pendingTimers, isEmpty);

      unawaited(output.play());
      async.elapse(const Duration(seconds: 1));
      expect(player.playing, isTrue);
      expect(events, ['0', '1', '2', 'held']);
    });

    standing('a file that moves in between starts the count of files again', (async) {
      async.elapse(const Duration(seconds: 5));
      expect(events, ['0', '1', '2']);
      player.position = const Duration(milliseconds: 100);
      async.elapse(const Duration(seconds: 1));
      player.position = Duration.zero;
      add(3);
      async.flushMicrotasks();
      player.become(ProcessingState.ready, 1);
      async.elapse(const Duration(seconds: 3));

      expect(events, ['0', '1', '2', '3', 'dry']);
      expect(player.playing, isTrue);
    });

    standing('one that is seen to move is not asked', (async) {
      player.become(ProcessingState.ready, 0, position: const Duration(milliseconds: 3));
      async.flushMicrotasks();
      expect(async.pendingTimers, isEmpty);
      async.elapse(long);
      expect(player.starts, 0);

      player.become(ProcessingState.ready, 1);
      async.elapse(almost + moment);
      expect(player.starts, 1); // but the next file is looked at again
      player.position = const Duration(milliseconds: 3);
      async.elapse(almost + moment);
    });

    standing('a file that is still loading is waited for', (async) {
      player.become(ProcessingState.buffering, 0);
      async.flushMicrotasks();
      expect(async.pendingTimers, isEmpty);
      async.elapse(long);
      expect(player.starts, 0);

      player.become(ProcessingState.ready, 0);
      async.elapse(almost);
      expect(player.starts, 0);
      async.elapse(moment);
      expect(player.starts, 1);
    });

    standing('nothing is looked at while paused, nor during a call', (async) {
      unawaited(output.pause());
      async.flushMicrotasks();
      expect(async.pendingTimers, isEmpty);
      async.elapse(long);
      unawaited(output.play());
      async.elapse(almost);
      expect(player.starts, 0);

      player.interrupt(playing: false);
      async.flushMicrotasks();
      expect(async.pendingTimers, isEmpty);
      async.elapse(long);
      expect(player.starts, 0);
      expect(events, ['0', 'held']);

      player.interrupt(playing: true);
      async.elapse(almost + moment);
      expect(player.starts, 1);
      expect(events, ['0', 'held', 'goes on']);
    });

    standing('a very short file is given time to end, at the speed it has', (async) {
      player
        ..speed = 0.75
        ..become(ProcessingState.ready, 1, duration: const Duration(milliseconds: 600));
      async.elapse(const Duration(milliseconds: 1299));
      expect(player.starts, 0);
      async.elapse(moment);
      expect(player.starts, 1);
    });

    standing('nothing is left to wait for after another book, or close', (async) {
      expect(async.pendingTimers, hasLength(1));
      unawaited(output.clear());
      async.flushMicrotasks();
      expect(async.pendingTimers, isEmpty);

      add(7);
      async.flushMicrotasks();
      unawaited(output.play());
      async.flushMicrotasks();
      expect(async.pendingTimers, hasLength(1)); // closed like this
    });

    standing('is only looked for on Apple systems, where it was seen', (async) {
      expect(async.pendingTimers, isEmpty);
    }, platform: TargetPlatform.android);
  });
}

/// A player whose commands take as long as the test wants.
class _FakePlayer extends Fake implements AudioPlayer {
  _FakePlayer() {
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

  /// Where the player really is. It tells that only with a change of the playlist.
  @override
  Duration position = Duration.zero;

  @override
  double speed = 1;

  /// How often it was told to start by setting its speed.
  int starts = 0;

  /// Whether it then loads for a moment.
  bool buffersWhenStarted = false;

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

  /// The player comes to the file at [index]. On Apple systems one it cannot play has no
  /// [duration], and is refused only then.
  Future<void> arrive(int index, {Duration duration = const Duration(seconds: 1)}) {
    become(ProcessingState.ready, index, duration: duration);
    return pumpEventQueue();
  }

  /// The file at [index] cannot be played: the player stops there until it is given a new playlist.
  /// On Apple systems it forgets its place when the playlist is changed after that ([thenAt]).
  void refuse(int index, {int? thenAt}) {
    become(ProcessingState.idle, index);
    _errors.add(PlayerException(0, 'secret path', index));
    if (thenAt != null) become(ProcessingState.idle, thenAt);
  }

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
    become(ProcessingState.ready, 0);
    return null;
  }

  @override
  Future<void> addAudioSource(AudioSource audioSource) async {
    await hold.future;
    _sources.add(audioSource);
  }

  @override
  Future<void> removeAudioSourceAt(int index) async {
    await holdRemoval.future;
    _sources.removeAt(index);
    if (playbackEvent case PlaybackEvent(:final processingState, :final currentIndex?)
        when currentIndex > index) {
      become(processingState, currentIndex - 1);
    }
  }

  @override
  Future<void> removeAudioSourceRange(int start, int end) async {
    await hold.future;
    _sources.removeRange(start, end);
    if (playbackEvent.currentIndex case final index?) {
      become(
        playbackEvent.processingState,
        index,
        duration: playbackEvent.duration,
        position: position,
      );
    }
  }

  @override
  Future<void> play() async {
    playing = true;
    _events.add(PlayerEvent(playbackEvent: playbackEvent, playing: playing));
  }

  @override
  Future<void> pause() async {
    playing = false;
    _events.add(PlayerEvent(playbackEvent: playbackEvent, playing: playing));
  }

  /// A call comes, or is over.
  void interrupt({required bool playing}) {
    this.playing = playing;
    _events.add(PlayerEvent(playbackEvent: playbackEvent, playing: playing));
  }

  @override
  Future<void> setSpeed(double speed) async {
    starts++;
    // As just_audio does: it tells where it would be by now, not where it is.
    if (playbackEvent case PlaybackEvent(:final processingState, :final currentIndex?)) {
      become(
        processingState,
        currentIndex,
        duration: playbackEvent.duration,
        position: position + const Duration(milliseconds: 500),
      );
    }
    await hold.future;
    if (!buffersWhenStarted) return;
    scheduleMicrotask(() {
      become(ProcessingState.buffering, 0);
      scheduleMicrotask(() => scheduleMicrotask(() => become(ProcessingState.ready, 0)));
    });
  }

  @override
  Future<void> dispose() => (_events.close(), _errors.close()).wait;
}
