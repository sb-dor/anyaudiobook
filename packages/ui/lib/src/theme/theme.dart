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
);

final ThemeData _appDarkTheme = _theme(
  AppColors.dark,
  brightness: Brightness.dark,
  onPrimary: const Color(0xFF15191C),
  error: const Color(0xFFF2B8B5),
  onError: const Color(0xFF601410),
);

/// Material widgets read the scheme: ink is the accent, so that neither the voice's yellow nor the
/// notes' blue appears anywhere by default.
ThemeData _theme(
  AppColors colors, {
  required Brightness brightness,
  required Color onPrimary,
  required Color error,
  required Color onError,
}) => ThemeData(
  colorScheme: ColorScheme(
    brightness: brightness,
    primary: colors.ink,
    onPrimary: onPrimary,
    secondary: colors.ink,
    onSecondary: onPrimary,
    error: error,
    onError: onError,
    surface: colors.surface,
    onSurface: colors.ink,
    onSurfaceVariant: colors.muted,
    outline: colors.line,
    outlineVariant: colors.line,
  ),
  scaffoldBackgroundColor: colors.background,
  fontFamily: AppFonts.interface,
  package: AppFonts.package,
  extensions: <ThemeExtension<Object?>>[colors],
);
