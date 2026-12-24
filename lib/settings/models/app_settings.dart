import 'package:meta/meta.dart';

/// The theme the user chose: day, night, or as the system.
enum ThemeChoice { system, light, dark }

/// What the user chose for the whole app.
@immutable
final class AppSettings {
  const AppSettings({
    required this.theme,
    required this.readingSize,
    required this.speed,
    required this.defaultVoice,
    required this.voiceChosen,
  });

  /// What a new install starts with.
  const AppSettings.defaults()
    : theme = ThemeChoice.system,
      readingSize = 1,
      speed = 1,
      defaultVoice = 0,
      voiceChosen = false;

  /// The sizes of book text, from small to large.
  static const List<double> readingSizes = <double>[17, 19, 21, 24, 28];

  /// The speeds of the voice, in the order a tap on the speed button goes through them.
  static const List<double> speeds = <double>[1, 1.25, 1.5, 2, .75];

  /// How many voices the app has.
  static const int voiceCount = 10;

  /// Day, night, or as the system.
  final ThemeChoice theme;

  /// The index into [readingSizes].
  final int readingSize;

  /// One of [speeds].
  final double speed;

  /// The voice that reads a book that has none of its own, from 0 to [voiceCount] - 1.
  final int defaultVoice;

  /// Whether the user has been through the choice of a voice at the first launch.
  final bool voiceChosen;

  AppSettings copyWith({
    ThemeChoice? theme,
    int? readingSize,
    double? speed,
    int? defaultVoice,
    bool? voiceChosen,
  }) => AppSettings(
    theme: theme ?? this.theme,
    readingSize: readingSize ?? this.readingSize,
    speed: speed ?? this.speed,
    defaultVoice: defaultVoice ?? this.defaultVoice,
    voiceChosen: voiceChosen ?? this.voiceChosen,
  );

  @override
  bool operator ==(Object other) =>
      other is AppSettings &&
      other.theme == theme &&
      other.readingSize == readingSize &&
      other.speed == speed &&
      other.defaultVoice == defaultVoice &&
      other.voiceChosen == voiceChosen;

  @override
  int get hashCode => Object.hash(theme, readingSize, speed, defaultVoice, voiceChosen);

  @override
  String toString() =>
      'AppSettings{theme: ${theme.name}, readingSize: $readingSize, speed: $speed, '
      'defaultVoice: $defaultVoice, voiceChosen: $voiceChosen}';
}
