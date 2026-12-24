import 'dart:async';

import 'package:anyaudiobook/narration/data/audio_output.dart';
import 'package:anyaudiobook/narration/data/speech_maker.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:just_audio/just_audio.dart';

/// What the real player does only now and then: `integration_test/audio_output_test.dart` has the
/// rest.
void main() {
  late _FakePlayer player;
  late AudioOutput output;
  late List<String> events;
  late List<Object> errors;

  setUp(() {
    player = _FakePlayer();
    errors = <Object>[];
    events = <String>[];
    output = AudioOutput(player: player, onError: (error, _) => errors.add(error));
    output.started.listen((sentence) => events.add('$sentence'));
    output.ranDry.listen((_) => events.add('dry'));
  });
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

  void _become(ProcessingState state, int index, {Duration? duration}) {
    playbackEvent = PlaybackEvent(processingState: state, currentIndex: index, duration: duration);
    _events.add(PlayerEvent(playbackEvent: playbackEvent, playing: playing));
  }

  /// The player comes to the file at [index]. On Apple systems one it cannot play has no
  /// [duration], and is refused only then.
  Future<void> arrive(int index, {Duration duration = const Duration(seconds: 1)}) {
    _become(ProcessingState.ready, index, duration: duration);
    return pumpEventQueue();
  }

  /// The file at [index] cannot be played: the player stops there until it is given a new playlist.
  /// On Apple systems it forgets its place when the playlist is changed after that ([thenAt]).
  void refuse(int index, {int? thenAt}) {
    _become(ProcessingState.idle, index);
    _errors.add(PlayerException(0, 'secret path', index));
    if (thenAt != null) _become(ProcessingState.idle, thenAt);
  }

  /// The file that plays ends, and the player does not see the ones after it.
  void complete() => _become(ProcessingState.completed, playbackEvent.currentIndex ?? 0);

  @override
  Future<Duration?> setAudioSources(
    List<AudioSource> audioSources, {
    bool preload = true,
    int? initialIndex,
    Duration? initialPosition,
    ShuffleOrder? shuffleOrder,
  }) async {
    await hold.future;
    if (gone.contains((audioSources.first as UriAudioSource).uri.toFilePath())) {
      _become(ProcessingState.idle, 0);
      throw PlayerException(0, 'secret path', 0);
    }
    _sources
      ..clear()
      ..addAll(audioSources);
    _become(ProcessingState.ready, 0);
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
      _become(processingState, currentIndex - 1);
    }
  }

  @override
  Future<void> removeAudioSourceRange(int start, int end) async {
    await hold.future;
    _sources.removeRange(start, end);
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

  @override
  Future<void> setSpeed(double speed) => hold.future;

  @override
  Future<void> dispose() => (_events.close(), _errors.close()).wait;
}
