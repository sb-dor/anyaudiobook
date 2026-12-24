import 'dart:convert';

import 'package:anyaudiobook/_core/localization/localization.dart';
import 'package:anyaudiobook/_core/widget/titled_screen.dart';
import 'package:anyaudiobook/home/widgets/home_screen.dart';
import 'package:anyaudiobook/settings/bloc/settings_bloc.dart';
import 'package:anyaudiobook/settings/models/app_settings.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ui/ui.dart';

import 'helpers/pump_app.dart';

Future<BuildContext> _pumpApp(WidgetTester tester, {AppSettings? settings}) async {
  await pumpApp(tester, settings: settings ?? const AppSettings.defaults());
  return tester.element(find.byType(HomeScreen));
}

void main() {
  testWidgets('the app starts in the Library', (tester) async {
    final title = Localization.of(await _pumpApp(tester)).libraryTitle;

    expect(find.widgetWithText(TitledScreen, title), findsOneWidget);
  });

  testWidgets('the theme follows the system', (tester) async {
    tester.platformDispatcher.platformBrightnessTestValue = Brightness.dark;
    addTearDown(tester.platformDispatcher.clearPlatformBrightnessTestValue);

    final context = await _pumpApp(tester);

    expect(context.colors.background, AppColors.dark.background);
  });

  testWidgets('a stored theme wins over the system', (tester) async {
    tester.platformDispatcher.platformBrightnessTestValue = Brightness.dark;
    addTearDown(tester.platformDispatcher.clearPlatformBrightnessTestValue);

    final context = await _pumpApp(
      tester,
      settings: const AppSettings.defaults().copyWith(theme: ThemeMode.light),
    );

    expect(context.colors.background, AppColors.light.background);
  });

  testWidgets('saving another theme repaints the app', (tester) async {
    final dependencies = await pumpApp(tester);

    dependencies.settingsBloc.add(
      SettingsEvent.save(const AppSettings.defaults().copyWith(theme: ThemeMode.dark)),
    );
    await tester.pumpAndSettle();

    final context = tester.element(find.byType(HomeScreen));
    expect(context.colors.background, AppColors.dark.background);
  });

  for (final (system, app) in <(double, double)>[(.8, 1), (1.3, 1.3), (3, 1.5)]) {
    testWidgets('a system text scale of $system becomes $app', (tester) async {
      tester.platformDispatcher.textScaleFactorTestValue = system;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);

      final context = await _pumpApp(tester);

      expect(MediaQuery.textScalerOf(context).scale(10), 10 * app);
    });
  }

  testWidgets('the licence page lists both font licences', (tester) async {
    LicenseRegistry.reset();
    addTearDown(LicenseRegistry.reset);
    registerFontLicenses();

    final entries = await tester.runAsync(() => LicenseRegistry.licenses.toList());

    final texts = {
      for (final entry in entries!)
        entry.packages.single: entry.paragraphs.map((paragraph) => paragraph.text).join('\n'),
    };
    for (final (font, copyright) in const [
      ('Onest', 'The Onest Project Authors'),
      ('Literata', 'The Literata Project Authors'),
    ]) {
      expect(texts[font], allOf(contains(copyright), contains('SIL OPEN FONT LICENSE')));
    }
  });

  testWidgets('both fonts ship with the app', (tester) async {
    final manifest = await tester.runAsync(() => rootBundle.loadString('FontManifest.json'));

    final families = [
      for (final entry in jsonDecode(manifest!) as List<Object?>)
        if (entry case {'family': final String family}) family,
    ];
    expect(families, containsAll(<String>['packages/ui/Onest', 'packages/ui/Literata']));
  });
}
