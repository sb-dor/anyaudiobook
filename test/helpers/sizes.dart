import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'pump_app.dart';

/// The windows every screen is tried in.
const List<Size> windows = <Size>[Size(360, 640), Size(951, 669), Size(1280, 800)];

const List<Locale> languages = <Locale>[Locale('en'), Locale('ru')];

/// A window of [size] in [locale] with the largest text the layouts are made for.
void setLargeText(WidgetTester tester, Size size, Locale locale) {
  setWindow(tester, size);
  tester.platformDispatcher
    ..textScaleFactorTestValue = 1.5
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
