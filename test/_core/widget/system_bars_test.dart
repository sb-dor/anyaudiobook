import 'package:anyaudiobook/settings/models/app_settings.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../helpers/pump_app.dart';

void main() {
  /// Starts the app on [platform] and gives the style its bars were last asked to have, and the
  /// system UI modes it asked for.
  Future<(SystemUiOverlayStyle?, List<Object?>)> start(
    WidgetTester tester,
    TargetPlatform platform, {
    ThemeChoice theme = ThemeChoice.system,
  }) async {
    final modes = <Object?>[];
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(SystemChannels.platform, (
      call,
    ) async {
      if (call.method == 'SystemChrome.setEnabledSystemUIMode') modes.add(call.arguments);
      return null;
    });
    addTearDown(
      () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        SystemChannels.platform,
        null,
      ),
    );
    debugDefaultTargetPlatformOverride = platform;
    try {
      setWindow(tester, const Size(390, 844));
      await pumpApp(tester, settings: const AppSettings.defaults().copyWith(theme: theme));
      await tester.pumpAndSettle();
      return (SystemChrome.latestStyle, modes);
    } finally {
      debugDefaultTargetPlatformOverride = null;
    }
  }

  for (final (theme, icons) in const [
    (ThemeChoice.light, Brightness.dark),
    (ThemeChoice.dark, Brightness.light),
  ]) {
    testWidgets('on Android the app runs behind clear bars, ${theme.name}', (tester) async {
      final (style, modes) = await start(tester, TargetPlatform.android, theme: theme);

      expect(modes, ['SystemUiMode.edgeToEdge']);
      expect(style?.statusBarColor, Colors.transparent);
      expect(style?.statusBarIconBrightness, icons);
      expect(style?.systemNavigationBarColor, Colors.transparent);
      expect(style?.systemNavigationBarDividerColor, Colors.transparent);
      expect(style?.systemNavigationBarIconBrightness, icons);
      // Android would lay a veil of its own over a clear bar.
      expect(style?.systemNavigationBarContrastEnforced, isFalse);
      expect(style?.systemStatusBarContrastEnforced, isFalse);
    });
  }

  testWidgets('iOS keeps its bars as they were', (tester) async {
    final (_, modes) = await start(tester, TargetPlatform.iOS);

    expect(modes, isEmpty);
  });
}
