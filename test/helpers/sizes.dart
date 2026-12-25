import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'pump_app.dart';

/// The windows every screen is tried in.
const List<Size> windows = <Size>[Size(360, 640), Size(951, 669), Size(1280, 800)];

/// Small phones on their side, and a window of a desktop made as low.
const List<Size> lowWindows = <Size>[Size(640, 360), Size(667, 375), Size(600, 400)];

const List<Locale> languages = <Locale>[Locale('en'), Locale('ru')];

/// A window of [size] in [locale] with the largest text the layouts are made for, or at [scale].
void setLargeText(WidgetTester tester, Size size, Locale locale, {double scale = 1.5}) {
  setWindow(tester, size);
  tester.platformDispatcher
    ..textScaleFactorTestValue = scale
    ..localesTestValue = <Locale>[locale];
  addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
  addTearDown(tester.platformDispatcher.clearLocalesTestValue);
}

/// Lets transitions end, also where an endless progress bar keeps the app from settling.
Future<void> settle(WidgetTester tester) async {
  await tester.pump();
  await tester.pump(const Duration(seconds: 1));
  await tester.pump(const Duration(seconds: 1));
}

/// Text half as large again, as Android 14 and later draws it: small text grows by all of the
/// setting, large text less, and from 30 on not at all.
class AndroidLargeText extends TextScaler {
  const AndroidLargeText();

  static const List<(double, double)> _sizes = <(double, double)>[
    (0, 0),
    (8, 12),
    (10, 15),
    (12, 18),
    (14, 22),
    (18, 24),
    (20, 26),
    (24, 28),
    (30, 30),
  ];

  @override
  double scale(double fontSize) {
    for (var i = 1; i < _sizes.length; i++) {
      final (from, drawnFrom) = _sizes[i - 1];
      final (to, drawnTo) = _sizes[i];
      if (fontSize <= to) {
        return drawnFrom + (drawnTo - drawnFrom) * (fontSize - from) / (to - from);
      }
    }
    return fontSize;
  }

  @override
  double get textScaleFactor => 1.5;
}
