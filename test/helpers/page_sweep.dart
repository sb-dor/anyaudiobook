import 'dart:ui' show DisplayFeature;

import 'package:flutter/foundation.dart' show LicenseRegistry;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'folds.dart';
import 'fonts.dart';
import 'pages.dart';
import 'sizes.dart';

/// Russian has the longer words; one English setting goes with it. `--dart-define=ALL_TEXTS=true`
/// tries both languages at every size of text, which takes twice as long.
final List<(Locale, double)> _texts = [
  for (final locale in languages)
    for (final scale in const [1.0, 1.3, 1.5])
      if (const bool.fromEnvironment('ALL_TEXTS') || locale.languageCode == 'ru' || scale == 1.5)
        (locale, scale),
];

/// Tries every page in a window of [size]: without a fold, and by one down and one across, in the
/// middle and off it.
void testSmallWindow(Size size) => testPages(
  '${size.width.round()}x${size.height.round()}',
  size,
  features: [
    null,
    for (final part in const [.35, .5, .65]) ...[
      foldDown(size, x: size.width * part),
      foldAcross(size, y: size.height * part),
    ],
  ],
  texts: _texts,
  // The line of Flutter's title is higher than its bar with large text, though not its words.
  except: const {'a licence'},
);

/// Tries every page but [except] in a window of [size], with each of [features] and [texts].
///
/// Each file under test/home/sweeps has a few windows only: files run side by side, and the tests of
/// one file do not.
void testPages(
  String what,
  Size size, {
  required List<(Locale, double)> texts,
  List<DisplayFeature?> features = const [null],
  Set<String> except = const {},
}) {
  setUpAll(loadAppFonts);
  setUp(useOneLicence);
  tearDown(LicenseRegistry.reset);

  group('$what fits', () {
    for (final MapEntry(key: page, value: open) in pages.entries) {
      if (except.contains(page)) continue;
      testWidgets(page, (tester) async {
        for (final feature in features) {
          for (final locale in {for (final (locale, _) in texts) locale}) {
            // Opened once in each language: the size of the text changes under it, which takes a
            // fifth of the time of another start.
            var isOpen = false;
            for (final (_, scale) in texts.where((text) => text.$1 == locale)) {
              setLargeText(tester, size, locale, scale: scale);
              tester.view.displayFeatures = [?feature];
              if (isOpen) {
                _scrollToStart(tester);
                await settle(tester);
              } else {
                await open(PageRun(tester, locale));
                isOpen = true;
              }
              await expectFits(
                tester,
                page,
                'in $locale, text $scale, ${feature?.bounds}',
                fold: feature?.bounds,
              );
            }
          }
        }
      });
    }
  });
}

void _scrollToStart(WidgetTester tester) {
  for (final scrollable in tester.stateList<ScrollableState>(find.byType(Scrollable))) {
    scrollable.position.jumpTo(scrollable.position.minScrollExtent);
  }
}
