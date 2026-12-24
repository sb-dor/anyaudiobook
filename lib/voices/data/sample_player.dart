import 'dart:async';

import 'package:anyaudiobook/narration/data/sound_session.dart';
import 'package:just_audio/just_audio.dart';
import 'package:meta/meta.dart';

/// The recorded sentence of [voice], which ships with the app.
@visibleForTesting
String sampleAsset(int voice, {required bool russian}) =>
    'assets/voice_samples/${voice}_${russian ? 'ru' : 'en'}.m4a';

/// Plays the samples of the voices, one at a time.
abstract interface class ISamplePlayer {
  /// Plays the sample of [voice] in place of the one that is playing. Completes when it is over:
  /// at its end, stopped, or replaced by another; throws when it cannot be played.
  Future<void> play(int voice, {required bool russian});

  /// Stops the sample that is playing, if there is one.
  Future<void> stop();
}

/// [ISamplePlayer] with `just_audio`.
final class SamplePlayer implements ISamplePlayer {
  SamplePlayer({
    required this._sound,
    @visibleForTesting this._createPlayer = AudioPlayer.new,
    @visibleForTesting this._clearCache = AudioPlayer.clearAssetCache,
  });

  final ISoundSession _sound;
  final AudioPlayer Function() _createPlayer;
  final Future<void> Function() _clearCache;

  /// Made for the first sample. Between samples it is stopped, which frees the decoder. It hears of a
  /// call by itself, and pauses.
  AudioPlayer? _player;

  /// The number of the last request: an earlier one has been replaced or stopped.
  int _request = 0;

  @override
  Future<void> play(int voice, {required bool russian}) async {
    final request = ++_request;
    final player = _player ??= _createPlayer();
    try {
      await player.stop();
      if (request != _request) return;
      final grant = await _sound.take(SoundUser.sample);
      if (grant != SoundGrant.granted || request != _request) return;
      await player.setAsset(sampleAsset(voice, russian: russian));
      if (request != _request) return;
      await _playToEnd(player);
    } on Object {
      // What stopped it also interrupts the loading of its file, which is no failure.
      if (request != _request) return;
      // The package plays a copy of the asset, which may have been written only in part.
      try {
        await _clearCache();
      } on Object {
        // Nothing was copied yet. What is told is why the sample does not play.
      }
      rethrow;
    } finally {
      // Also after an interruption, such as a call: the package would go on with it afterwards.
      if (request == _request) {
        await player.stop();
        // Another one may have come meanwhile.
        if (request == _request) await _sound.release(SoundUser.sample);
      }
    }
  }

  @override
  Future<void> stop() async {
    final request = ++_request;
    final player = _player;
    if (player == null) return;
    await player.stop();
    if (request == _request) await _sound.release(SoundUser.sample);
  }

  /// Completes when [player] no longer plays. Its own `play` cannot be waited for: it never
  /// completes when the system refuses the sound.
  Future<void> _playToEnd(AudioPlayer player) async {
    final over = Completer<void>();
    final states = player.playerStateStream.listen((_) {
      // Asked of the player: the stream first repeats a state from before.
      final playing = player.playing && player.processingState != ProcessingState.completed;
      if (!playing && !over.isCompleted) over.complete();
    });
    void fail(Object error, StackTrace stackTrace) {
      if (!over.isCompleted) over.completeError(error, stackTrace);
    }

    final errors = player.errorStream.listen((error) => fail(error, StackTrace.current));
    try {
      unawaited(player.play().onError(fail));
      await over.future;
    } finally {
      await states.cancel();
      await errors.cancel();
    }
  }
}
