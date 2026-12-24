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

/// The colours of everything [finder]'s render object paints, as 32-bit values: a `Paint` rounds
/// the components of a [Color].
Set<int> _paintedColors(WidgetTester tester, Finder finder) {
  final colors = <int>{};
  expect(
    finder,
    paints..everything((method, arguments) {
      for (final argument in arguments) {
        if (argument is Paint) colors.add(argument.color.toARGB32());
      }
      return true;
    }),
  );
  return colors;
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

  for (final (name, theme) in <(String, ThemeData)>[
    ('day', AppThemeData.light()),
    ('night', AppThemeData.dark()),
  ]) {
    group('$name Material defaults', () {
      final colors = theme.extension<AppColors>()!;

      for (final (widget, child) in <(String, Widget)>[
        ('progress bar', const LinearProgressIndicator(value: .5)),
        ('slider', Slider(value: .5, onChanged: (_) {})),
      ]) {
        testWidgets('the $widget shows its value apart from its track', (tester) async {
          await tester.pumpWidget(
            MaterialApp(
              theme: theme,
              home: Scaffold(body: child),
            ),
          );

          final painted = _paintedColors(
            tester,
            find.byType(widget == 'slider' ? Slider : LinearProgressIndicator),
          );
          expect(painted, containsAll(<int>[colors.ink.toARGB32(), colors.line.toARGB32()]));
        });
      }

      test('container roles are apart from the accent and readable', () {
        final scheme = theme.colorScheme;
        for (final (container, on) in <(Color, Color)>[
          (scheme.primaryContainer, scheme.onPrimaryContainer),
          (scheme.secondaryContainer, scheme.onSecondaryContainer),
          (scheme.tertiaryContainer, scheme.onTertiaryContainer),
          (scheme.errorContainer, scheme.onErrorContainer),
          (scheme.surfaceContainerHighest, scheme.onSurface),
        ]) {
          expect(container, isNot(scheme.primary));
          expect(_contrast(container, on), greaterThanOrEqualTo(4.5), reason: '$container $on');
        }
        // A snack bar: ink behind, text and action on it.
        for (final on in <Color>[scheme.onInverseSurface, scheme.inversePrimary]) {
          expect(_contrast(scheme.inverseSurface, on), greaterThanOrEqualTo(4.5), reason: '$on');
        }
      });

      // Material draws the boundaries of controls with `outline` and dividers with
      // `outlineVariant`.
      test('outlines of controls are visible', () {
        expect(_contrast(theme.colorScheme.outline, colors.surface), greaterThanOrEqualTo(3));
        expect(theme.colorScheme.outlineVariant, colors.line);
      });

      testWidgets('the radial progress indicator is ink, as blue belongs to notes', (tester) async {
        // A scheme with another accent: the colour must come from AppColors.
        await tester.pumpWidget(
          MaterialApp(
            theme: theme.copyWith(colorScheme: const ColorScheme.light()),
            home: const Scaffold(body: RadialProgressIndicator()),
          ),
        );

        expect(find.byType(RadialProgressIndicator), paints..arc(color: colors.ink));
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
