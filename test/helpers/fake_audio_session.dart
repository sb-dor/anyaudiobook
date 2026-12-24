import 'dart:async';

import 'package:audio_session/audio_session.dart';
import 'package:flutter_test/flutter_test.dart';

/// The session of the package, with the events of a device.
class FakeAudioSession extends Fake implements AudioSession {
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

  /// Holds the answer to every request for the sound until completed. What the answer will be is
  /// looked up then.
  Completer<void>? asking;

  /// Holds the giving back until completed.
  Completer<void>? givingBack;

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
    await (active ? asking : givingBack)?.future;
    if (failure case final Exception failure) throw failure;
    return !active || granted;
  }
}
