import 'package:anyaudiobook/_core/localization/generated/generated_localization.dart';
import 'package:meta/meta.dart';

/// One of the voices that read.
@immutable
final class Voice {
  const Voice({required this.index, required this.female});

  /// The engine's number of the voice, and its place in [voices].
  final int index;

  final bool female;

  /// The name, as the voice says it in its samples: another name needs new samples.
  String name(GeneratedLocalization localization) => switch (index) {
    0 => localization.voiceNora,
    1 => localization.voiceAlice,
    2 => localization.voiceVera,
    3 => localization.voiceJune,
    4 => localization.voiceMila,
    5 => localization.voiceOscar,
    6 => localization.voiceTheo,
    7 => localization.voiceDaniel,
    8 => localization.voiceMax,
    9 => localization.voiceLeo,
    _ => throw RangeError.index(index, voices),
  };
}

/// The voices of the app, in the engine's order.
const List<Voice> voices = <Voice>[
  Voice(index: 0, female: true),
  Voice(index: 1, female: true),
  Voice(index: 2, female: true),
  Voice(index: 3, female: true),
  Voice(index: 4, female: true),
  Voice(index: 5, female: false),
  Voice(index: 6, female: false),
  Voice(index: 7, female: false),
  Voice(index: 8, female: false),
  Voice(index: 9, female: false),
];
