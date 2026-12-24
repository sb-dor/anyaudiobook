import 'package:anyaudiobook/narration/data/speech_maker.dart';

/// Sounds the sentences it is given, one after another.
///
/// The commands take effect in the order they are given, and none has to be waited for. The streams
/// are synchronous: no event arrives after a command that made it untrue.
abstract interface class IAudioOutput {
  /// The sentence that now sounds. Told once for a sentence that comes in two pieces.
  Stream<int> get started;

  /// The last of what was given has ended.
  Stream<void> get ranDry;

  /// Whether it plays, told only when something other than [play] and [pause] changed it: `false`
  /// for a call or unplugged headphones, `true` when the call is over.
  Stream<bool> get playing;

  /// Puts [audio] after everything given before. May come twice for one [sentence]: its beginning,
  /// then the rest.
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
