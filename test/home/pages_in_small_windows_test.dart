import 'package:flutter/foundation.dart' show LicenseRegistry;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../helpers/folds.dart';
import '../helpers/fonts.dart';
import '../helpers/pages.dart';
import '../helpers/sizes.dart';

/// Russian has the longer words; one English setting goes with it. `--dart-define=ALL_TEXTS=true`
/// tries both languages at every size of text, which takes twice as long.
final List<(Locale, double)> _texts = [
  for (final locale in languages)
    for (final scale in const [1.0, 1.3, 1.5])
      if (const bool.fromEnvironment('ALL_TEXTS') || locale.languageCode == 'ru' || scale == 1.5)
        (locale, scale),
];

/// The switch of the languages can break these until it shrinks its labels.
const Set<String> _switch = {'English', 'Русский'};

/// The inside of an ordinary foldable where everything is shown larger, whole or split.
void main() {
  setUpAll(loadAppFonts);
  setUp(useOneLicence);
  tearDown(LicenseRegistry.reset);

  for (final size in const [
    Size(656, 679),
    Size(647, 539),
    Size(568, 589),
    Size(561, 467),
    Size(518, 647),
  ]) {
    group('${size.width.round()}x${size.height.round()} fits, by its fold,', () {
      for (final MapEntry(key: page, value: open) in pages.entries) {
        // The line of Flutter's title is higher than its bar with large text, though not its words.
        if (page == 'a licence') continue;
        testWidgets(page, (tester) async {
          for (final part in const [.35, .5, .65]) {
            for (final feature in [
              foldDown(size, x: size.width * part),
              foldAcross(size, y: size.height * part),
            ]) {
              for (final (locale, scale) in _texts) {
                setLargeText(tester, size, locale, scale: scale);
                tester.view.displayFeatures = [feature];
                await open(PageRun(tester, locale));
                await expectFitsByFold(
                  tester,
                  page,
                  feature.bounds,
                  'in $locale, text $scale, ${feature.bounds}',
                  except: _switch,
                );
              }
            }
          }
        });
      }
    });
  }
}
