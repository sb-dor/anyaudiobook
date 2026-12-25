import 'package:anyaudiobook/_core/localization/localization.dart';
import 'package:anyaudiobook/listening/widgets/sentence_controls.dart';
import 'package:cupertino_ui/cupertino_ui.dart' show GlobalCupertinoLocalizations;
import 'package:flutter_localizations/flutter_localizations.dart' show GlobalWidgetsLocalizations;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ui/ui.dart' show AppThemeData;

import '../../helpers/fonts.dart';
import '../../helpers/pump_app.dart';
import '../../helpers/sizes.dart';

void main() {
  setUpAll(loadAppFonts);

  /// Shows the buttons in a row [width] wide, and tells how large their names are.
  Future<Map<String, double>> sizesOfNames(
    WidgetTester tester,
    double width,
    Locale locale,
    double scale,
  ) async {
    setWindow(tester, const Size(800, 600));
    final dependencies = await pumpApp(tester);
    setLargeText(tester, Size(width, 600), locale, scale: scale);
    await tester.pumpWidget(
      dependencies.inject(
        child: MaterialApp(
          theme: AppThemeData.light(),
          locale: locale,
          localizationsDelegates: const <LocalizationsDelegate<Object?>>[
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
            Localization.delegate,
          ],
          supportedLocales: Localization.supportedLocales,
          home: const Material(
            child: Center(
              child: SentenceControls(direction: Axis.horizontal, size: ControlsSize.compact),
            ),
          ),
        ),
      ),
    );
    final names = find.descendant(of: find.byType(SentenceControls), matching: find.byType(Text));
    return {
      for (final element in names.evaluate())
        if (find.byElementPredicate((other) => other == element) case final name)
          tester.widget<Text>(name).data!:
              12 * scale * tester.getRect(name).height / tester.getSize(name).height,
    };
  }

  for (final locale in languages) {
    for (final width in [240.0, 268.0, 296.0, 312.0, 336.0, 358.0]) {
      testWidgets('large text makes no name smaller than usual, $width wide in $locale', (
        tester,
      ) async {
        for (final scale in [1.05, 1.15, 1.3, 1.5]) {
          final names = await sizesOfNames(tester, width, locale, scale);
          expect(names, hasLength(2));
          expect(tester.takeException(), isNull);
          for (final MapEntry(key: name, value: size) in names.entries) {
            // 12, but for a hair: "Paragraph" on the smallest phone is that much less in any text.
            expect(size, greaterThan(11.9), reason: '$name at $scale');
          }
        }
      });
    }
  }

  testWidgets('a phone keeps the five buttons in one row at large text', (tester) async {
    await sizesOfNames(tester, 336, const Locale('en'), 1.5);
    final rows = {
      for (final name in find.byType(Text).evaluate())
        tester.getCenter(find.byWidget(name.widget)).dy.round(),
    };
    expect(rows, hasLength(1));
  });
}
