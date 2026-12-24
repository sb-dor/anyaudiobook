import 'dart:io';
import 'dart:math' as math;

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ui/ui.dart';

List<Color> _fields(AppColors colors) => <Color>[
  colors.background,
  colors.surface,
  colors.ink,
  colors.muted,
  colors.line,
  colors.voice,
  colors.spokenBackground,
  colors.spokenInk,
  colors.noteBackground,
  colors.noteInk,
];

/// The WCAG contrast ratio.
double _contrast(Color a, Color b) {
  final (x, y) = (a.computeLuminance(), b.computeLuminance());
  return (math.max(x, y) + .05) / (math.min(x, y) + .05);
}

Future<void> _loadFont(String name) async {
  final bytes = File('fonts/$name.ttf').readAsBytesSync();
  await (FontLoader(
    'packages/ui/$name',
  )..addFont(Future.value(ByteData.sublistView(bytes)))).load();
}

double _textWidth(String family, FontWeight weight) {
  final painter = TextPainter(
    text: TextSpan(
      text: 'Слушать книгу, listen to the book',
      style: TextStyle(fontFamily: family, package: 'ui', fontSize: 40, fontWeight: weight),
    ),
    textDirection: TextDirection.ltr,
  )..layout();
  final width = painter.width;
  painter.dispose();
  return width;
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('the day and night colours are the ones of the design', () {
    expect(_fields(AppColors.light), const <Color>[
      Color(0xFFF3F5F6),
      Color(0xFFFFFFFF),
      Color(0xFF15191C),
      Color(0xFF55606A),
      Color(0xFFDCE1E4),
      Color(0xFFFFE14D),
      Color(0xFFFFE14D),
      Color(0xFF15191C),
      Color(0xFFD3E5FF),
      Color(0xFF1D4A86),
    ]);
    expect(_fields(AppColors.dark), const <Color>[
      Color(0xFF0F1214),
      Color(0xFF1A1F23),
      Color(0xFFE4E8EA),
      Color(0xFF9DA8AF),
      Color(0xFF2C3338),
      Color(0xFFF2D74A),
      Color(0xFF574900),
      Color(0xFFFFF0A3),
      Color(0xFF1C3558),
      Color(0xFFA9CBFF),
    ]);
  });

  test('lerp moves every colour', () {
    expect(_fields(AppColors.light.lerp(AppColors.dark, 1)), _fields(AppColors.dark));
    expect(_fields(AppColors.light.lerp(AppColors.dark, 0)), _fields(AppColors.light));
  });

  for (final (name, theme) in <(String, ThemeData)>[
    ('day', AppThemeData.light()),
    ('night', AppThemeData.dark()),
  ]) {
    group(name, () {
      final colors = theme.extension<AppColors>()!;

      test('text is readable', () {
        for (final (ink, background) in <(Color, Color)>[
          (colors.ink, colors.background),
          (colors.muted, colors.background),
          (colors.spokenInk, colors.spokenBackground),
          (colors.noteInk, colors.noteBackground),
          (theme.colorScheme.onPrimary, theme.colorScheme.primary),
        ]) {
          expect(_contrast(ink, background), greaterThanOrEqualTo(4.5), reason: '$ink $background');
        }
      });

      test('Material widgets use the design colours and the interface font', () {
        expect(theme.scaffoldBackgroundColor, colors.background);
        expect(theme.colorScheme.surface, colors.surface);
        expect(theme.colorScheme.onSurface, colors.ink);
        expect(theme.textTheme.bodyMedium?.fontFamily, 'packages/ui/Onest');
      });
    });
  }

  for (final family in const ['Onest', 'Literata']) {
    test('$family is a variable font whose weight follows fontWeight', () async {
      await _loadFont(family);
      final regular = _textWidth(family, FontWeight.w400);
      // w500 is too close to w400 for the engine to fake a bold: only the font's axis widens it.
      expect(_textWidth(family, FontWeight.w500), greaterThan(regular));
      expect(_textWidth(family, FontWeight.w700), greaterThan(_textWidth(family, FontWeight.w500)));
    });
  }
}
