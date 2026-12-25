import 'dart:ui' show DisplayFeature, DisplayFeatureState, DisplayFeatureType;

import 'package:anyaudiobook/_core/widget/message_bar.dart';
import 'package:anyaudiobook/library/widgets/library_screen.dart';
import 'package:anyaudiobook/listening/widgets/small_player_bar.dart';
import 'package:flutter/foundation.dart' show LicenseRegistry;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../helpers/folds.dart';
import '../helpers/fonts.dart';
import '../helpers/in_view.dart';
import '../helpers/pages.dart';
import '../helpers/sizes.dart';

final List<(String, Size, DisplayFeature)> _folds = [
  ('across', const Size(852, 883), foldAcross(const Size(852, 883))),
  ('down', const Size(852, 883), foldDown(const Size(852, 883))),
  // Where a fold leaves less: a flip phone, low windows, and a hinge off the middle.
  ('across a flip phone', const Size(411, 960), foldAcross(const Size(411, 960))),
  ('across, above the middle', const Size(411, 960), foldAcross(const Size(411, 960), y: 380)),
  ('across a low window', const Size(844, 390), foldAcross(const Size(844, 390))),
  ('down a low window', const Size(844, 390), foldDown(const Size(844, 390))),
  ('down, a hinge', const Size(1114, 720), fold(const Rect.fromLTWH(540, 0, 34, 720), hinge: true)),
];

void main() {
  setUpAll(loadAppFonts);
  setUp(useOneLicence);
  tearDown(LicenseRegistry.reset);

  group('beside a fold that runs down', () {
    const size = Size(852, 883);
    final feature = foldDown(size);

    Future<PageRun> window(WidgetTester tester) async {
      setLargeText(tester, size, const Locale('en'), scale: 1);
      tester.view.displayFeatures = [feature];
      return PageRun(tester, const Locale('en'));
    }

    testWidgets('a library where no book was opened offers the newest at the left', (tester) async {
      final run = await window(tester);
      await pages['books of which none was opened']!(run);

      // The newest is the first of the list, and is not repeated among the others.
      final start = find.widgetWithText(FilledButton, 'Start listening');
      expect(tester.getRect(start).right, lessThan(feature.bounds.left));
      // On the cover and beside it.
      final newest = find.text('Book number 2').evaluate();
      expect(newest, hasLength(2));
      for (final element in newest) {
        final finder = find.byElementPredicate((other) => other == element);
        expect(tester.getRect(finder).right, lessThan(feature.bounds.left));
      }
      expect(tester.getRect(find.text('Other books')).left, greaterThan(feature.bounds.right));
      expect(
        tester.getRect(find.text('Book number 3').first).left,
        greaterThan(feature.bounds.right),
      );
    });

    testWidgets('the player of the book open stands in the right half', (tester) async {
      final run = await window(tester);
      await pages['the voices, a book open']!(run);

      expect(
        tester.getRect(find.byType(SmallPlayerBar)).left,
        greaterThanOrEqualTo(feature.bounds.right),
      );
    });

    testWidgets('a message ends before the fold', (tester) async {
      final run = await window(tester);
      await run.start();
      showMessage(tester.element(find.byType(LibraryScreen)), 'This voice cannot be heard. ' * 5);
      await settle(tester);

      expectClearOfFold(tester, feature.bounds);
    });
  });

  testWidgets('the licences use the whole window over a flat fold without a gap', (tester) async {
    const size = Size(852, 883);
    setLargeText(tester, size, const Locale('en'), scale: 1);
    tester.view.displayFeatures = const [
      DisplayFeature(
        bounds: Rect.fromLTWH(426, 0, 0, 883),
        type: DisplayFeatureType.fold,
        state: DisplayFeatureState.postureFlat,
      ),
    ];
    await pages['the licences']!(PageRun(tester, const Locale('en')));

    expect(tester.getSize(find.byType(LicensePage)), size);
  });

  for (final (what, size, feature) in _folds) {
    group(
      'a fold $what (${size.width.round()}x${size.height.round()}) is crossed by nothing of',
      () {
        for (final MapEntry(key: page, value: open) in pages.entries) {
          testWidgets(page, (tester) async {
            for (final (locale, scale) in textSettings) {
              final reason = 'in $locale, text $scale';
              setLargeText(tester, size, locale, scale: scale);
              tester.view.displayFeatures = [feature];
              await open(PageRun(tester, locale));
              expect(tester.takeException(), isNull, reason: reason);
              expectClearOfFold(tester, feature.bounds, reason: reason);
              if (isOurs(page)) expectWholeWords(tester, except: bookTitles, reason: reason);
              // Nor while it scrolls, and every button can be brought into sight whole.
              for (final button in buttonsOnTop()) {
                if (button.evaluate().isEmpty) continue;
                await tester.ensureVisible(button);
                await tester.pump();
                expect(tester.takeException(), isNull, reason: reason);
                expectClearOfFold(tester, feature.bounds, reason: reason);
                if (isOurs(page)) expectInView(tester, button, reason: reason);
              }
            }
          });
        }
      },
    );
  }
}
