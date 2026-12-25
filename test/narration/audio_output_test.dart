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
    output.stuckAt.listen((sentence) => events.add('stuck at $sentence'));
  }

  setUp(create);
  tearDown(() => output.close());

  void add(int sentence) =>
      unawaited(output.add(sentence, SpokenAudio(path: '/$sentence.wav', length: Duration.zero)));

  /// In fake time.
  void timed(
    String description,
    void Function(FakeAsync async) body, {
    TargetPlatform platform = TargetPlatform.android,
  }) {
    test(description, () {
      debugDefaultTargetPlatformOverride = platform;
      addTearDown(() {
        debugDefaultTargetPlatformOverride = null;
        create(); // what was made on the fake time cannot be closed on the real one
      });
      fakeAsync((async) {
        create(); // what is made outside does not run on this time
        try {
          body(async);
        } finally {
          unawaited(output.close());
          async.flushMicrotasks();
        }
        expect(async.pendingTimers, isEmpty);
      });
    });
  }

  /// Plays 0, with 1 and 2 after it. The player has only the next one.
  void playThree(FakeAsync async) {
    unawaited(output.play());
    [0, 1, 2].forEach(add);
    async.flushMicrotasks();
    expect(events, ['0']);
    expect(player.files, ['/0.wav', '/1.wav']);
  }

  /// The player comes to the file at [index] and is given the next one.
  void arrive(FakeAsync async, int index) {
    player.become(ProcessingState.ready, index);
    async.elapse(const Duration(milliseconds: 100));
  }

  timed('the player has the file that sounds, the next one and two heard ones', (async) {
    unawaited(output.play());
    [0, 1, 2, 3, 4, 5].forEach(add);
    async.flushMicrotasks();
    expect(player.files, ['/0.wav', '/1.wav']);
    arrive(async, 1);
    expect(player.files, ['/0.wav', '/1.wav', '/2.wav']);
    arrive(async, 2);
    expect(player.files, ['/0.wav', '/1.wav', '/2.wav', '/3.wav']);
    arrive(async, 3);
    expect(player.files, ['/1.wav', '/2.wav', '/3.wav', '/4.wav']);
    arrive(async, 3);
    expect(player.files, ['/2.wav', '/3.wav', '/4.wav', '/5.wav']);
    expect(events, ['0', '1', '2', '3', '4']);
  });

  // On Apple systems the player announces the next file a moment before it comes to it. A change just
  // then took that file out and put it back: 0.1 seconds of silence before it.
  timed('the next file is given only when the player has surely come to this one', (async) {
    playThree(async);
    player.become(ProcessingState.ready, 1);
    async.elapse(const Duration(milliseconds: 99));
    expect(player.files, ['/0.wav', '/1.wav']);
    async.elapse(const Duration(milliseconds: 1));
    expect(player.files, ['/0.wav', '/1.wav', '/2.wav']);

    // The voice only just keeps up: the file comes in that moment.
    player.become(ProcessingState.ready, 2);
    async.flushMicrotasks();
    add(3);
    async.elapse(const Duration(milliseconds: 99));
    expect(player.files, hasLength(3));
    async.elapse(const Duration(milliseconds: 1));
    expect(player.files, ['/0.wav', '/1.wav', '/2.wav', '/3.wav']);

    // Later there is nothing to wait for.
    arrive(async, 3);
    add(4);
    async.flushMicrotasks();
    expect(player.files, ['/1.wav', '/2.wav', '/3.wav', '/4.wav']);
  });

  timed('a file that ends before the next was given: that one follows', (async) {
    playThree(async);
    player.become(ProcessingState.ready, 1);
    async.elapse(const Duration(milliseconds: 50));
    player.complete();
    async.elapse(const Duration(seconds: 1));

    expect(events, ['0', '1', '2']);
    expect(player.files, ['/2.wav']);
  });

  // On Apple systems such a change holds up the file that sounds, in the middle of a word.
  timed('the playlist is never changed while a file waits in it', (async) {
    unawaited(output.play());
    add(0);
    async.flushMicrotasks();
    var given = 1;
    // Now and then the voice only just keeps up, and then several come at once.
    for (final more in [1, 0, 3, 2, 0, 0, 1, 1, 4, 0, 0, 0, 1]) {
      for (var i = 0; i < more; i++) {
        add(given++);
      }
      async.flushMicrotasks();
      if (player.isAtLast) continue;
      arrive(async, player.playbackEvent.currentIndex! + 1);
    }
    while (!player.isAtLast) {
      arrive(async, player.playbackEvent.currentIndex! + 1);
    }

    expect(events, [for (var i = 0; i < given; i++) '$i']);
    expect(player.waitingAtChanges.length, greaterThan(given));
    expect(player.waitingAtChanges, everyElement(0));
  });

  timed('a file ends while the next is being given to the player: that one follows', (async) {
    playThree(async);
    player.hold = Completer<void>();
    arrive(async, 1);
    player.complete();
    async.flushMicrotasks();
    player.hold.complete();
    async.flushMicrotasks();

    expect(events, ['0', '1', '2']);
    expect(errors, isEmpty);
  });

  timed('dropped: what the player did not have yet does not come either', (async) {
    playThree(async);
    unawaited(output.dropAfterCurrent());
    async.flushMicrotasks();
    expect(player.files, ['/0.wav']);

    add(1);
    async.flushMicrotasks();
    expect(player.files, ['/0.wav', '/1.wav']);
    arrive(async, 1);
    player.complete();
    async.flushMicrotasks();
    expect(events, ['0', '1', 'dry']);
  });

  timed('a file refused while another is given to the player: the one after it follows', (async) {
    playThree(async);
    add(3);
    player.hold = Completer<void>();
    arrive(async, 1);
    player.refuse(1);
    async.flushMicrotasks();
    player.hold.complete();
    async.flushMicrotasks();

    expect(errors, [
      isA<SpeechException>().having((e) => e.problem, 'problem', SpeechProblem.playback),
    ]);
    expect(events, ['0', '1', '2']);
    expect(player.files, ['/2.wav', '/3.wav']);
  });

  timed('the last file refused while the ones after it are dropped: dry', (async) {
    playThree(async);
    player.hold = Completer<void>();
    unawaited(output.dropAfterCurrent());
    async.flushMicrotasks();
    player.refuse(0);
    async.flushMicrotasks();
    player.hold.complete();
    async.flushMicrotasks();

    expect(errors, hasLength(1));
    expect(events, ['0', 'dry']);
  });

  timed('on Apple systems the place is lost with that file: nothing heard sounds again', (async) {
    playThree(async);
    arrive(async, 1);
    arrive(async, 2);
    player.hold = Completer<void>();
    add(3);
    async.flushMicrotasks();
    player.refuse(2, thenAt: 0);
    async.flushMicrotasks();
    player.hold.complete();
    async.flushMicrotasks();

    expect(player.files, ['/3.wav']);
    expect(events, ['0', '1', '2', '3']);
    expect(errors, hasLength(1));
  });

  timed('a file refused while a heard one is taken out: the one after it follows', (async) {
    unawaited(output.play());
    [0, 1, 2, 3, 4, 5].forEach(add);
    async.flushMicrotasks();
    arrive(async, 1);
    arrive(async, 2);
    player.holdRemoval = Completer<void>();
    arrive(async, 3);
    player.refuse(3, thenAt: 0);
    async.flushMicrotasks();
    player.holdRemoval.complete();
    async.flushMicrotasks();

    expect(player.files, ['/4.wav', '/5.wav']);
    expect(events, ['0', '1', '2', '3', '4']);
    expect(errors, hasLength(1));
  });

  timed('a file that the player comes to but cannot play has not started', (async) {
    playThree(async);
    player.become(ProcessingState.ready, 1, duration: Duration.zero);
    async.flushMicrotasks();
    player.refuse(1);
    async.flushMicrotasks();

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

  timed('two refused, and two after them: those are heard', (async) {
    playThree(async);
    [3, 4].forEach(add);
    async.flushMicrotasks();
    player.gone.add('/2.wav');
    player.refuse(1);
    async.flushMicrotasks();

    expect(events, ['0', '3']);
    expect(player.files, ['/3.wav', '/4.wav']);
    expect(errors, hasLength(2));
  });

  timed('a file refused while everything is cleared is of no interest', (async) {
    playThree(async);
    player.hold = Completer<void>();
    arrive(async, 1);
    player.refuse(1);
    unawaited(output.clear());
    player.hold.complete();
    async.flushMicrotasks();

    expect(errors, isEmpty);
    expect(events, ['0', '1']);
  });

  timed('dropped just as the sentence ends: the ready ones are not heard, and it is dry', (async) {
    playThree(async);
    player.hold = Completer<void>();
    // Behind this one the drop has to wait, and the sentence ends before its turn.
    unawaited(output.setSpeed(2));
    unawaited(output.dropAfterCurrent());
    player.complete();
    async.flushMicrotasks();
    player.hold.complete();
    async.flushMicrotasks();

    expect(events, ['0', 'dry']);
  });

  test('dropped before the first sentence sounds: that one is still heard', () async {
    [0, 0, 1, 2].forEach(add);
    unawaited(output.dropAfterCurrent());
    unawaited(output.play());
    await pumpEventQueue();

    expect(player.files, ['/0.wav', '/0.wav']);
    expect(events, ['0']);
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

  timed('loading again fails with something else than a refused file: still dry in the end', (
    async,
  ) {
    playThree(async);
    player
      ..broken = StateError('interrupted')
      ..refuse(0);
    async.flushMicrotasks();

    expect(errors, [isA<SpeechException>(), isStateError, isStateError]);
    expect(events, ['0', 'dry']);
  });

  group('a player that stands still', () {
    /// In fake time, with 0 to 2 given and 0 begun at the position zero.
    void standing(
      String description,
      void Function(FakeAsync async) body, {
      TargetPlatform platform = TargetPlatform.macOS,
    }) {
      timed(description, (async) {
        unawaited(output.play());
        [0, 1, 2].forEach(add);
        async.flushMicrotasks();
        expect(events, ['0']);
        body(async);
      }, platform: platform);
    }

    const almost = Duration(milliseconds: 499);
    const moment = Duration(milliseconds: 1);
    const long = Duration(minutes: 1);

    standing('is started again after half a second, and then left alone', (async) {
      async.elapse(almost);
      expect(player.starts, 0);
      async.elapse(moment);
      expect(player.starts, 1);

      player.reached = const Duration(milliseconds: 480);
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

    standing('over three files in a row: given up, and told where that began', (async) {
      async.elapse(long);

      expect(events, ['0', '1', '2', 'stuck at 0']);
      expect(errors, hasLength(3));
      expect(player.playing, isFalse);
      expect(async.pendingTimers, isEmpty);

      // Nothing of it is left; the same again is really tried again.
      events.clear();
      player.starts = 0;
      unawaited(output.play());
      [0, 1, 2].forEach(add);
      async.elapse(almost + moment);
      expect(events, ['0']);
      expect(player.playing, isTrue);
      expect(player.starts, 1);
      async.elapse(long);
      expect(events, ['0', '1', '2', 'stuck at 0']);
    });

    standing('over two files, and then a jump: the count starts again', (async) {
      async.elapse(const Duration(seconds: 5));
      expect(events, ['0', '1', '2']);
      unawaited(output.clear());
      unawaited(output.play());
      [7, 8, 9].forEach(add);
      async.elapse(long);

      expect(events, ['0', '1', '2', '7', '8', '9', 'stuck at 7']);
    });

    standing('a short file heard in between, never asked about, starts the count again', (async) {
      async.elapse(const Duration(seconds: 5));
      expect(events, ['0', '1', '2']);
      player.become(ProcessingState.ready, 0, duration: const Duration(milliseconds: 200));
      add(3);
      async.elapse(const Duration(milliseconds: 200));
      player.become(ProcessingState.ready, 1);
      async.elapse(const Duration(seconds: 3));

      expect(events, ['0', '1', '2', '3', 'dry']);
    });

    standing('and so does one that ends before the next is there', (async) {
      async.elapse(const Duration(seconds: 5));
      player.complete();
      async.flushMicrotasks();
      add(3);
      async.elapse(const Duration(seconds: 3));

      expect(events, ['0', '1', '2', 'dry', '3', 'dry']);
    });

    standing('a file that moves in between starts the count of files again', (async) {
      async.elapse(const Duration(seconds: 5));
      expect(events, ['0', '1', '2']);
      player.reached = const Duration(milliseconds: 100);
      async.elapse(const Duration(seconds: 1));
      player.reached = Duration.zero;
      add(3);
      async.flushMicrotasks();
      player.become(ProcessingState.ready, 1);
      async.elapse(const Duration(seconds: 3));

      expect(events, ['0', '1', '2', '3', 'dry']);
      expect(player.playing, isTrue);
    });

    standing('a healthy file is asked once, and so is the next one', (async) {
      player.reached = const Duration(milliseconds: 480);
      async.elapse(long);
      expect(player.starts, 1);

      player.become(ProcessingState.ready, 1);
      async.elapse(long);
      expect(player.starts, 2);
      // On Apple systems each one holds up the file that plays for about 0.1 seconds.
      expect(player.changes, 0);
      expect(events, ['0', '1']);
      expect(errors, isEmpty);
    });

    standing('that does not answer is asked by a change, when the file should be over', (async) {
      player
        ..reached = const Duration(milliseconds: 480)
        ..answers = false;
      async.elapse(almost + moment);
      expect(player.starts, 1);
      async.elapse(const Duration(milliseconds: 5499)); // the length, and the half second
      expect(player.changes, 0);
      async.elapse(moment);
      expect(player.changes, 1);
      async.elapse(long);
      expect(player.starts, 2);
      expect(player.changes, 1);
      expect(errors, isEmpty);
    });

    standing('nor is an event from before the question an answer', (async) {
      player
        ..answers = false
        ..stale = const Duration(milliseconds: 438);
      async.elapse(const Duration(seconds: 6));
      expect(player.starts, 2);
      expect(player.changes, 1);
    });

    standing('the next file, told with the position of the one before: is started again', (async) {
      player.reached = const Duration(milliseconds: 438);
      async.elapse(const Duration(seconds: 1));
      expect(player.starts, 1);

      // Its length is known before its position, and then nothing more comes.
      player
        ..reached = Duration.zero
        ..become(ProcessingState.ready, 1, position: const Duration(milliseconds: 438));
      async.flushMicrotasks();
      player.become(ProcessingState.ready, 1);
      async.elapse(almost);
      expect(player.starts, 1);
      async.elapse(moment);
      expect(player.starts, 2);
      async.elapse(almost + moment);
      expect(player.starts, 3);
    });

    standing('the next file, come to while the last one is asked: is started again', (async) {
      player.hold = Completer<void>();
      async.elapse(almost + moment);
      expect(player.starts, 1);
      player.become(ProcessingState.ready, 1);
      async.flushMicrotasks();
      player.hold.complete();
      async.elapse(almost + moment);

      expect(player.starts, 2);
    });

    standing('after a pause, whose events tell a position made up: is started again', (async) {
      unawaited(output.pause());
      async.flushMicrotasks();
      unawaited(output.play());
      async.elapse(almost);
      expect(player.starts, 0);
      async.elapse(moment);
      expect(player.starts, 1);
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
