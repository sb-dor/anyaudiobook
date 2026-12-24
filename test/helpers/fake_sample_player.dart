import 'dart:async';

import 'package:anyaudiobook/voices/data/sample_player.dart';

/// A player a test drives by hand: a sample plays until [end], [ISamplePlayer.stop] or the next.
class FakeSamplePlayer implements ISamplePlayer {
  /// What was asked for, in order: `3_ru` or `stop`.
  final List<String> calls = <String>[];

  /// Fails every sample while set.
  Exception? failure;

  Completer<void>? _playing;

  bool get playing => _playing != null;

  @override
  Future<void> play(int voice, {required bool russian}) async {
    end();
    calls.add('${voice}_${russian ? 'ru' : 'en'}');
    if (failure case final Exception failure) throw failure;
    await (_playing = Completer<void>()).future;
  }

  @override
  Future<void> stop() async {
    calls.add('stop');
    end();
  }

  /// The sample is over.
  void end() {
    _playing?.complete();
    _playing = null;
  }
}
