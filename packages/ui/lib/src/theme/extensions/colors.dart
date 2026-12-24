import 'package:material_ui/material_ui.dart';

/// The app's colours, one set for the day and one for the night.
///
/// Yellow ([voice], [spokenBackground]) belongs to the voice and blue ([noteBackground]) to notes:
/// nothing else uses either.
@immutable
final class AppColors extends ThemeExtension<AppColors> {
  const AppColors({
    required this.background,
    required this.surface,
    required this.ink,
    required this.muted,
    required this.line,
    required this.voice,
    required this.spokenBackground,
    required this.spokenInk,
    required this.noteBackground,
    required this.noteInk,
  });

  static const AppColors light = AppColors(
    background: Color(0xFFF3F5F6),
    surface: Color(0xFFFFFFFF),
    ink: Color(0xFF15191C),
    muted: Color(0xFF55606A),
    line: Color(0xFFDCE1E4),
    voice: Color(0xFFFFE14D),
    spokenBackground: Color(0xFFFFE14D),
    spokenInk: Color(0xFF15191C),
    noteBackground: Color(0xFFD3E5FF),
    noteInk: Color(0xFF1D4A86),
  );

  static const AppColors dark = AppColors(
    background: Color(0xFF0F1214),
    surface: Color(0xFF1A1F23),
    ink: Color(0xFFE4E8EA),
    muted: Color(0xFF9DA8AF),
    line: Color(0xFF2C3338),
    voice: Color(0xFFF2D74A),
    spokenBackground: Color(0xFF574900),
    spokenInk: Color(0xFFFFF0A3),
    noteBackground: Color(0xFF1C3558),
    noteInk: Color(0xFFA9CBFF),
  );

  final Color background;

  /// Cards, bars and sheets.
  final Color surface;

  /// Text, icons and the primary button.
  final Color ink;

  /// Secondary text.
  final Color muted;

  /// Dividers, borders and the empty part of a progress bar.
  final Color line;

  /// The voice: its progress and the button that starts it.
  final Color voice;

  /// Behind the sentence the voice is on.
  final Color spokenBackground;

  /// The text of the sentence the voice is on.
  final Color spokenInk;

  /// Behind a sentence with a note.
  final Color noteBackground;

  /// The text on [noteBackground].
  final Color noteInk;

  @override
  AppColors copyWith({
    Color? background,
    Color? surface,
    Color? ink,
    Color? muted,
    Color? line,
    Color? voice,
    Color? spokenBackground,
    Color? spokenInk,
    Color? noteBackground,
    Color? noteInk,
  }) => AppColors(
    background: background ?? this.background,
    surface: surface ?? this.surface,
    ink: ink ?? this.ink,
    muted: muted ?? this.muted,
    line: line ?? this.line,
    voice: voice ?? this.voice,
    spokenBackground: spokenBackground ?? this.spokenBackground,
    spokenInk: spokenInk ?? this.spokenInk,
    noteBackground: noteBackground ?? this.noteBackground,
    noteInk: noteInk ?? this.noteInk,
  );

  @override
  AppColors lerp(covariant AppColors? other, double t) => other == null
      ? this
      : AppColors(
          background: Color.lerp(background, other.background, t)!,
          surface: Color.lerp(surface, other.surface, t)!,
          ink: Color.lerp(ink, other.ink, t)!,
          muted: Color.lerp(muted, other.muted, t)!,
          line: Color.lerp(line, other.line, t)!,
          voice: Color.lerp(voice, other.voice, t)!,
          spokenBackground: Color.lerp(spokenBackground, other.spokenBackground, t)!,
          spokenInk: Color.lerp(spokenInk, other.spokenInk, t)!,
          noteBackground: Color.lerp(noteBackground, other.noteBackground, t)!,
          noteInk: Color.lerp(noteInk, other.noteInk, t)!,
        );
}

/// `context.colors.voice` in widgets.
extension AppColorsContext on BuildContext {
  /// The colours of the closest theme; the day or night set when it carries none.
  AppColors get colors {
    final theme = Theme.of(this);
    return theme.extension<AppColors>() ??
        switch (theme.brightness) {
          Brightness.light => AppColors.light,
          Brightness.dark => AppColors.dark,
        };
  }
}
