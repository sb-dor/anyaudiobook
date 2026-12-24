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
