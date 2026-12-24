import 'dart:async';

import 'package:anyaudiobook/voices/data/sample_player.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:just_audio/just_audio.dart';

import '../helpers/fake_listening.dart';

/// The player of the package, driven by hand: it plays until [end], [interrupt] or [stop].
class _FakeAudioPlayer extends Fake implements AudioPlayer {
  final StreamController<PlayerState> _states = StreamController<PlayerState>.broadcast();
  final StreamController<PlayerException> _errors = StreamController<PlayerException>.broadcast();

  /// What was asked for, in order.
  final List<String> calls = <String>[];

  /// Whether a file goes on loading until [stop].
  bool slow = false;
  Completer<void>? _loading;

  Exception? loadFailure;

  @override
  bool playing = false;

  @override
  ProcessingState processingState = ProcessingState.idle;

  @override
  Stream<PlayerState> get playerStateStream => _states.stream;

  @override
  Stream<PlayerException> get errorStream => _errors.stream;

  @override
  Future<Duration?> setAsset(
    String assetPath, {
    String? package,
    bool preload = true,
    Duration? initialPosition,
    Object? tag,
  }) async {
    calls.add(assetPath);
    if (slow) await (_loading = Completer<void>()).future;
    if (loadFailure case final Exception failure) throw failure;
    processingState = ProcessingState.ready;
    return const Duration(seconds: 3);
  }

  /// As the package: it may never complete when the system refuses the sound.
  @override
  Future<void> play() {
    calls.add('play');
    playing = true;
    _tell();
    return Completer<void>().future;
  }

  @override
  Future<void> stop() async {
    calls.add('stop');
    _loading?.completeError(PlayerInterruptedException('Loading interrupted'));
    _loading = null;
    playing = false;
    processingState = ProcessingState.idle;
    _tell();
  }

  void end() {
    processingState = ProcessingState.completed;
    _tell();
  }

  /// A call comes in.
  void interrupt() {
    playing = false;
    _tell();
  }

  void fail() => _errors.add(PlayerException(1, 'broken', 0));

  void _tell() => _states.add(PlayerState(playing, processingState));
}

void main() {
  late _FakeAudioPlayer audio;
  late SamplePlayer player;
  late FakeSoundSession sound;
  late int cleared;

  setUp(() {
    audio = _FakeAudioPlayer();
    cleared = 0;
    sound = FakeSoundSession();
    player = SamplePlayer(
      sound: sound,
      createPlayer: () => audio,
      clearCache: () async => cleared++,
    );
  });

  /// Plays a sample and tells how it goes.
  ({List<Object> errors, bool Function() over}) play(int voice, {bool russian = false}) {
    final errors = <Object>[];
    var over = false;
    player
        .play(voice, russian: russian)
        .then<void>((_) {}, onError: errors.add)
        .whenComplete(() => over = true)
        .ignore();
    return (errors: errors, over: () => over);
  }

  test('plays the file of the voice and the language until its end', () async {
    final sample = play(3, russian: true);
    await pumpEventQueue();
    expect(audio.calls, ['stop', 'assets/voice_samples/3_ru.m4a', 'play']);
    expect(sample.over(), isFalse);

    audio.end();
    await pumpEventQueue();
    expect(sample.over(), isTrue);
    expect(sample.errors, isEmpty);
    // Lets go of the sound of the device.
    expect(audio.calls.last, 'stop');
  });

  test('a second sample stops the first', () async {
    final first = play(0);
    await pumpEventQueue();
    audio.calls.clear();

    final second = play(1);
    await pumpEventQueue();
    expect(first.over(), isTrue);
    expect(first.errors, isEmpty);
    expect(second.over(), isFalse);
    expect(audio.calls, ['stop', 'assets/voice_samples/1_en.m4a', 'play']);
    expect(audio.playing, isTrue);
  });

  test('a sample replaced while its file loads is not a failure and is not heard', () async {
    audio.slow = true;
    final first = play(0);
    await pumpEventQueue();
    audio.slow = false;
    final second = play(1);
    await pumpEventQueue();
    expect(first.over(), isTrue);
    expect(first.errors, isEmpty);
    expect(second.over(), isFalse);
    expect(audio.calls, [
      'stop',
      'assets/voice_samples/0_en.m4a',
      'stop',
      'assets/voice_samples/1_en.m4a',
      'play',
    ]);
    expect(cleared, 0);
  });

  test('stop ends the sample, also while its file loads', () async {
    final playing = play(0);
    await pumpEventQueue();
    await player.stop();
    await pumpEventQueue();
    expect(playing.over(), isTrue);

    audio
      ..calls.clear()
      ..slow = true;
    final loading = play(0);
    await pumpEventQueue();
    await player.stop();
    await pumpEventQueue();
    expect(loading.over(), isTrue);
    expect(loading.errors, isEmpty);
    expect(audio.calls, isNot(contains('play')));
  });

  test('stop before anything was played makes no player', () async {
    player = SamplePlayer(sound: sound, createPlayer: () => fail('made'), clearCache: () async {});
    await player.stop();
  });

  test('a call that interrupts the sample ends it for good', () async {
    final sample = play(0);
    await pumpEventQueue();
    audio.interrupt();
    await pumpEventQueue();
    expect(sample.over(), isTrue);
    expect(sample.errors, isEmpty);
    // Or the package would go on with it after the call.
    expect(audio.calls.last, 'stop');
  });

  test('a file that does not load is told, and is copied anew the next time', () async {
    audio.loadFailure = PlayerException(1, 'broken', 0);
    final sample = play(0);
    await pumpEventQueue();
    expect(sample.errors, [isA<PlayerException>()]);
    expect(cleared, 1);

    audio.loadFailure = null;
    final again = play(0);
    await pumpEventQueue();
    expect(again.over(), isFalse);
    expect(audio.playing, isTrue);
  });

  test('a cache that cannot be cleared does not hide why the sample failed', () async {
    player = SamplePlayer(
      sound: sound,
      createPlayer: () => audio,
      clearCache: () => throw StateError('no cache'),
    );
    audio.loadFailure = PlayerException(1, 'broken', 0);
    final sample = play(0);
    await pumpEventQueue();
    expect(sample.errors, [isA<PlayerException>()]);
  });

  test('a failure in the middle is told', () async {
    final sample = play(0);
    await pumpEventQueue();
    audio.fail();
    await pumpEventQueue();
    expect(sample.errors, [isA<PlayerException>()]);
    expect(audio.playing, isFalse);
  });

  group('the sound of the device', () {
    test('is taken for the sample, and given back at its end', () async {
      play(0);
      await pumpEventQueue();
      expect(sound.calls, ['take sample']);
      audio.end();
      await pumpEventQueue();
      expect(sound.calls, ['take sample', 'release sample']);
    });

    test('is given back when the sample is stopped, and when it fails', () async {
      play(0);
      await pumpEventQueue();
      await player.stop();
      await pumpEventQueue();
      expect(sound.users, isEmpty);
      expect(sound.calls.last, 'release sample');

      play(0);
      await pumpEventQueue();
      expect(sound.calls.last, 'take sample');
      audio.fail();
      await pumpEventQueue();
      expect(sound.calls.last, 'release sample');
    });

    test('goes from one sample to the next without a pause for other apps', () async {
      play(0);
      await pumpEventQueue();
      play(1);
      await pumpEventQueue();
      expect(sound.calls, ['take sample', 'take sample']);
    });

    test('that cannot be had ends the sample in silence', () async {
      sound.free = false;
      final sample = play(0);
      await pumpEventQueue();
      expect(sample.over(), isTrue);
      expect(sample.errors, isEmpty);
      expect(audio.calls, isNot(contains('play')));
    });
  });
}
