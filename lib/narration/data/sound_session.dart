import 'dart:async';

import 'package:audio_session/audio_session.dart';
import 'package:flutter/foundation.dart';

/// The sound of the device, which this app shares with other apps and with calls.
abstract interface class ISoundSession {
  /// What other apps, calls and headphones do to the sound.
  Stream<SoundInterruption> get interruptions;

  /// Takes the sound for [user], and so silences other apps. `false` when it cannot be had, as in a
  /// call. Never fails.
  Future<bool> take(SoundUser user);

  /// [user] is silent for now, and will take the sound again. Other apps stay as they are.
  void standBy(SoundUser user);

  /// [user] needs the sound no more: other apps may go on, unless another user sounds. Never fails.
  Future<void> release(SoundUser user);
}

/// Who in this app makes a sound.
enum SoundUser { book, sample }

enum SoundInterruption {
  /// A call or another app has taken the sound: silence until one of the others.
  began,

  /// The sound is back, and what was playing may go on.
  over,

  /// The sound is gone for good, or the headphones are: only the listener starts it again.
  lost,
}

/// [ISoundSession] with `audio_session`, set up for speech: heard with the silent switch of an iPhone
/// on, and paused rather than made quiet when another app speaks.
///
/// The players of the book must leave calls and headphones to this class: `just_audio` hears of them
/// only while something sounds, and not while a sentence is being prepared.
final class SoundSession implements ISoundSession {
  /// [onError] is told when the session could not be set up, taken or given back.
  SoundSession({
    required this._onError,
    @visibleForTesting Future<AudioSession> Function() open = _instance,
    @visibleForTesting this._isInCall = _isPhoneInCall,
  }) {
    _session = _setUp(open);
  }

  final void Function(Object error, StackTrace stackTrace) _onError;

  /// Asked on Android only.
  final Future<bool> Function() _isInCall;

  /// `null` when it could not be set up: then the players do as they like.
  late final Future<AudioSession?> _session;

  final StreamController<SoundInterruption> _interruptions =
      StreamController<SoundInterruption>.broadcast();

  final Set<SoundUser> _users = <SoundUser>{};

  /// Whether the device has given the sound to this app and not got it back.
  bool _isTaken = false;

  /// Whether a call or another app has it for a while.
  bool _isInterrupted = false;

  static Future<AudioSession> _instance() => AudioSession.instance;

  static Future<bool> _isPhoneInCall() async =>
      await AndroidAudioManager().getMode() != AndroidAudioHardwareMode.normal;

  Future<AudioSession?> _setUp(Future<AudioSession> Function() open) async {
    try {
      final session = await open();
      session.interruptionEventStream.listen(_onInterruption);
      session.becomingNoisyEventStream.listen((_) => _interruptions.add(SoundInterruption.lost));
      await session.configure(const AudioSessionConfiguration.speech());
      return session;
    } on Object catch (error, stackTrace) {
      _onError(error, stackTrace);
      return null;
    }
  }

  @override
  Stream<SoundInterruption> get interruptions => _interruptions.stream;

  void _onInterruption(AudioInterruptionEvent event) {
    // Android says so when another player has begun: it never tells that the sound is back.
    final forGood = _isAndroid && event.type == AudioInterruptionType.unknown;
    _isInterrupted = event.begin && !forGood;
    _interruptions.add(switch (event) {
      AudioInterruptionEvent(begin: true) when !forGood => SoundInterruption.began,
      AudioInterruptionEvent(begin: false, type: != AudioInterruptionType.unknown) =>
        SoundInterruption.over,
      _ => SoundInterruption.lost,
    });
  }

  @override
  Future<bool> take(SoundUser user) async {
    final isNew = _users.add(user);
    _isTaken = true;
    final session = await _session;
    if (session == null) return true;
    final wasInterrupted = _isInterrupted;
    if (wasInterrupted && _isAndroid) {
      if (await _hasCall()) {
        // To ask again is to give up the place in the queue: nobody would tell of the call's end.
        if (isNew) _users.remove(user);
        return false;
      }
      // The package asks the system only once until the sound is given back, and says yes to every
      // later request, even while another app has it.
      await _giveBack(session);
    }
    if (await _ask(session)) {
      _isInterrupted = false;
      return true;
    }
    if (_isAndroid) {
      _users.remove(user);
      _isInterrupted = false;
      await _giveBack(session);
      if (wasInterrupted) _interruptions.add(SoundInterruption.lost);
    } else if (isNew) {
      _users.remove(user);
    }
    return false;
  }

  Future<bool> _hasCall() async {
    try {
      return await _isInCall();
    } on Object catch (error, stackTrace) {
      _onError(error, stackTrace);
      return false;
    }
  }

  Future<bool> _ask(AudioSession session) async {
    try {
      return await session.setActive(true);
    } on Object catch (error, stackTrace) {
      // iOS fails the request of an app during a call.
      if (!_isInterrupted) _onError(error, stackTrace);
      return false;
    }
  }

  @override
  void standBy(SoundUser user) => _users.remove(user);

  @override
  Future<void> release(SoundUser user) async {
    _users.remove(user);
    if (_users.isNotEmpty || !_isTaken) return;
    _isTaken = false;
    if (await _session case final session?) await _giveBack(session);
  }

  Future<void> _giveBack(AudioSession session) async {
    try {
      await session.setActive(
        false,
        avAudioSessionSetActiveOptions: AVAudioSessionSetActiveOptions.notifyOthersOnDeactivation,
      );
    } on Object catch (error, stackTrace) {
      _onError(error, stackTrace);
    }
  }

  static bool get _isAndroid => defaultTargetPlatform == TargetPlatform.android;
}
