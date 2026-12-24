import 'package:material_ui/material_ui.dart';
import 'package:ui/src/theme/extensions/colors.dart';
import 'package:ui/src/theme/fonts.dart';

export 'package:ui/src/theme/extensions/colors.dart';
export 'package:ui/src/theme/fonts.dart';

/// {@template theme}
/// App theme data.
/// {@endtemplate}
extension type AppThemeData._(ThemeData data) implements ThemeData {
  /// {@macro theme}
  factory AppThemeData.light() => AppThemeData._(_appLightTheme);

  /// {@macro theme}
  factory AppThemeData.dark() => AppThemeData._(_appDarkTheme);
}

final ThemeData _appLightTheme = _theme(
  AppColors.light,
  brightness: Brightness.light,
  onPrimary: const Color(0xFFFFFFFF),
  error: const Color(0xFFB3261E),
  onError: const Color(0xFFFFFFFF),
  errorContainer: const Color(0xFFF9DEDC),
  onErrorContainer: const Color(0xFF410E0B),
);

final ThemeData _appDarkTheme = _theme(
  AppColors.dark,
  brightness: Brightness.dark,
  onPrimary: const Color(0xFF15191C),
  error: const Color(0xFFF2B8B5),
  onError: const Color(0xFF601410),
  errorContainer: const Color(0xFF8C1D18),
  onErrorContainer: const Color(0xFFF9DEDC),
);

/// Material widgets read the scheme: ink is the accent, so that neither the voice's yellow nor the
/// notes' blue appears anywhere by default.
ThemeData _theme(
  AppColors colors, {
  required Brightness brightness,
  required Color onPrimary,
  required Color error,
  required Color onError,
  required Color errorContainer,
  required Color onErrorContainer,
}) => ThemeData(
  colorScheme: ColorScheme(
    brightness: brightness,
    primary: colors.ink,
    onPrimary: onPrimary,
    secondary: colors.ink,
    onSecondary: onPrimary,
    error: error,
    onError: onError,
    // Unset, a container falls back to its accent: a progress track would be as dark as its value.
    primaryContainer: colors.line,
    onPrimaryContainer: colors.ink,
    secondaryContainer: colors.line,
    onSecondaryContainer: colors.ink,
    tertiaryContainer: colors.line,
    onTertiaryContainer: colors.ink,
    errorContainer: errorContainer,
    onErrorContainer: onErrorContainer,
    surface: colors.surface,
    surfaceContainerHighest: colors.line,
    onSurface: colors.ink,
    onSurfaceVariant: colors.muted,
    // Material draws the boundaries of controls with `outline` and dividers with the variant.
    outline: colors.muted,
    outlineVariant: colors.line,
  ),
  scaffoldBackgroundColor: colors.background,
  progressIndicatorTheme: ProgressIndicatorThemeData(
    color: colors.ink,
    linearTrackColor: colors.line,
  ),
  sliderTheme: SliderThemeData(
    activeTrackColor: colors.ink,
    inactiveTrackColor: colors.line,
    thumbColor: colors.ink,
  ),
  fontFamily: AppFonts.interface,
  package: AppFonts.package,
  extensions: <ThemeExtension<Object?>>[colors],
);
