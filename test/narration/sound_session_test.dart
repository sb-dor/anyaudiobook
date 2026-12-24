import 'dart:async';

import 'package:anyaudiobook/narration/data/sound_session.dart';
import 'package:audio_session/audio_session.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

/// The session of the package, with the events of a device.
class _FakeAudioSession extends Fake implements AudioSession {
  // A test may leave them open: nothing waits for them.
  // ignore: close_sinks
  final StreamController<AudioInterruptionEvent> interruptions =
      StreamController<AudioInterruptionEvent>.broadcast();
  // ignore: close_sinks
  final StreamController<void> noisy = StreamController<void>.broadcast();

  /// What was asked for, in order: `true`, `false`, or `false, others go on`.
  final List<String> calls = <String>[];
  AudioSessionConfiguration? setUp;

  bool granted = true;
  Exception? failure;

  @override
  Stream<AudioInterruptionEvent> get interruptionEventStream => interruptions.stream;

  @override
  Stream<void> get becomingNoisyEventStream => noisy.stream;

  @override
  Future<void> configure(AudioSessionConfiguration configuration) async => setUp = configuration;

  @override
  Future<bool> setActive(
    bool active, {
    AVAudioSessionSetActiveOptions? avAudioSessionSetActiveOptions,
    AndroidAudioFocusGainType? androidAudioFocusGainType,
    AndroidAudioAttributes? androidAudioAttributes,
    bool? androidWillPauseWhenDucked,
    AudioSessionConfiguration fallbackConfiguration = const AudioSessionConfiguration.music(),
  }) async {
    final others =
        avAudioSessionSetActiveOptions == AVAudioSessionSetActiveOptions.notifyOthersOnDeactivation;
    calls.add('$active${others ? ', others go on' : ''}');
    if (failure case final Exception failure) throw failure;
    return !active || granted;
  }
}

void main() {
  late _FakeAudioSession device;
  late SoundSession session;
  late List<Object> errors;
  late List<SoundInterruption> told;
  late bool inCall;

  Future<void> open(TargetPlatform platform) async {
    debugDefaultTargetPlatformOverride = platform;
    addTearDown(() => debugDefaultTargetPlatformOverride = null);
    session = SoundSession(
      open: () async => device,
      isInCall: () async => inCall,
      onError: (error, _) => errors.add(error),
    );
    session.interruptions.listen(told.add);
    await pumpEventQueue();
  }

  setUp(() {
    device = _FakeAudioSession();
    errors = <Object>[];
    told = <SoundInterruption>[];
    inCall = false;
  });

  Future<void> interrupt(AudioInterruptionType type, {required bool begin}) async {
    device.interruptions.add(AudioInterruptionEvent(begin, type));
    await pumpEventQueue();
  }

  test('is set up for speech, and heard with the silent switch on', () async {
    await open(TargetPlatform.iOS);
    expect(device.setUp?.avAudioSessionCategory, AVAudioSessionCategory.playback);
    expect(device.setUp?.avAudioSessionMode, AVAudioSessionMode.spokenAudio);
    expect(device.setUp?.androidAudioAttributes?.contentType, AndroidAudioContentType.speech);
    // Other apps play on until something is heard here.
    expect(device.calls, isEmpty);
  });

  test('is given back when nobody sounds any more', () async {
    await open(TargetPlatform.iOS);
    expect(await session.take(SoundUser.sample), SoundGrant.granted);
    await session.release(SoundUser.sample);
    expect(device.calls, ['true', 'false, others go on']);
    await session.release(SoundUser.sample);
    expect(device.calls, hasLength(2));
  });

  test('is not taken from a book that plays, when a sample ends', () async {
    await open(TargetPlatform.iOS);
    await session.take(SoundUser.sample);
    await session.take(SoundUser.book);
    await session.release(SoundUser.sample);
    expect(device.calls, ['true', 'true']);
  });

  test('stays with a paused book, but not after a sample', () async {
    await open(TargetPlatform.iOS);
    await session.take(SoundUser.book);
    session.standBy(SoundUser.book);
    expect(device.calls, ['true']);
    await session.take(SoundUser.sample);
    await session.release(SoundUser.sample);
    expect(device.calls, ['true', 'true', 'false, others go on']);
  });

  test('tells of a call and of its end', () async {
    await open(TargetPlatform.iOS);
    await interrupt(AudioInterruptionType.unknown, begin: true);
    await interrupt(AudioInterruptionType.pause, begin: false);
    expect(told, [SoundInterruption.began, SoundInterruption.over]);
    told.clear();
    // iOS does not want the sound to go on.
    await interrupt(AudioInterruptionType.unknown, begin: true);
    await interrupt(AudioInterruptionType.unknown, begin: false);
    expect(told, [SoundInterruption.began, SoundInterruption.lost]);
  });

  test('on Android tells a call from another player', () async {
    await open(TargetPlatform.android);
    await interrupt(AudioInterruptionType.pause, begin: true);
    await interrupt(AudioInterruptionType.pause, begin: false);
    await interrupt(AudioInterruptionType.unknown, begin: true);
    expect(told, [SoundInterruption.began, SoundInterruption.over, SoundInterruption.lost]);
  });

  test('tells of headphones pulled out', () async {
    await open(TargetPlatform.android);
    device.noisy.add(null);
    await pumpEventQueue();
    expect(told, [SoundInterruption.lost]);
  });

  test('on Android is not asked for in a call, or its end would not be told', () async {
    await open(TargetPlatform.android);
    await session.take(SoundUser.book);
    await interrupt(AudioInterruptionType.pause, begin: true);
    device.calls.clear();
    inCall = true;
    expect(await session.take(SoundUser.book), SoundGrant.later);
    // The book still waits: a sample that cannot sound does not give the sound back.
    expect(await session.take(SoundUser.sample), SoundGrant.later);
    await session.release(SoundUser.sample);
    expect(device.calls, isEmpty);

    expect(session.isInterrupted, isTrue);
    inCall = false;
    await interrupt(AudioInterruptionType.pause, begin: false);
    expect(told, [SoundInterruption.began, SoundInterruption.over]);
    expect(session.isInterrupted, isFalse);
    expect(await session.take(SoundUser.book), SoundGrant.granted);
  });

  test('on Android is refused for good in a call that found it given back', () async {
    await open(TargetPlatform.android);
    await session.take(SoundUser.book);
    await interrupt(AudioInterruptionType.pause, begin: true);
    await session.release(SoundUser.book);
    // The end of the call is told only to who still waits for the sound.
    inCall = true;
    device.granted = false;
    expect(await session.take(SoundUser.book), SoundGrant.refused);
  });

  test('on Android is asked for anew when another app has it, as the package would not', () async {
    await open(TargetPlatform.android);
    await session.take(SoundUser.book);
    await interrupt(AudioInterruptionType.pause, begin: true);
    device
      ..calls.clear()
      ..granted = false;
    expect(await session.take(SoundUser.book), SoundGrant.refused);
    // The last one: or the package would say yes to the next request without asking.
    expect([for (final call in device.calls) call.split(',').first], ['false', 'true', 'false']);
    // Nobody will tell that the sound is back.
    await pumpEventQueue();
    expect(told, [SoundInterruption.began, SoundInterruption.lost]);

    device
      ..calls.clear()
      ..granted = true;
    expect(await session.take(SoundUser.book), SoundGrant.granted);
  });

  test('that iOS refuses in a call is no error', () async {
    await open(TargetPlatform.iOS);
    await interrupt(AudioInterruptionType.unknown, begin: true);
    device.failure = PlatformException(code: '561017449');
    expect(await session.take(SoundUser.book), SoundGrant.later);
    expect(errors, isEmpty);
    // Its end is told, but the sound is still not to be had.
    await interrupt(AudioInterruptionType.pause, begin: false);
    expect(await session.take(SoundUser.book), SoundGrant.refused);
    expect(errors, hasLength(1));
  });

  test('that fails for no known reason is reported', () async {
    await open(TargetPlatform.iOS);
    device.failure = PlatformException(code: '1');
    expect(await session.take(SoundUser.book), SoundGrant.refused);
    expect(errors, hasLength(1));
  });

  test('that cannot be set up is reported, and does not silence the app', () async {
    session = SoundSession(
      open: () async => throw PlatformException(code: '1'),
      onError: (error, _) => errors.add(error),
    );
    await pumpEventQueue();
    expect(errors, hasLength(1));
    expect(await session.take(SoundUser.book), SoundGrant.granted);
    await session.release(SoundUser.book);
  });
}
