import 'dart:ui' show DisplayFeature, DisplayFeatureState, DisplayFeatureType;

import 'package:anyaudiobook/_core/localization/localization.dart';
import 'package:anyaudiobook/_core/widget/message_bar.dart';
import 'package:anyaudiobook/library/widgets/library_screen.dart';
import 'package:anyaudiobook/listening/widgets/small_player_bar.dart';
import 'package:anyaudiobook/voices/models/voice.dart';
import 'package:anyaudiobook/voices/widgets/voice_list.dart';
import 'package:flutter/foundation.dart' show LicenseRegistry;
import 'package:flutter/services.dart' show LogicalKeyboardKey;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../helpers/folds.dart';
import '../helpers/fonts.dart';
import '../helpers/in_view.dart';
import '../helpers/pages.dart';
import '../helpers/sizes.dart';

/// Where things stand by a fold. That nothing crosses one is tried in sweeps/.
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

  group('the halves', () {
    /// What has the focus after each press of Tab, until it comes round.
    Future<List<Rect>> focused(WidgetTester tester) async {
      final seen = <FocusNode, Rect>{};
      for (var i = 0; i < 40; i++) {
        await tester.sendKeyEvent(LogicalKeyboardKey.tab);
        await tester.pump();
        final node = FocusManager.instance.primaryFocus!;
        if (seen.containsKey(node)) break;
        seen[node] = node.rect;
      }
      return seen.values.toList();
    }

    for (final page in const ['the voices', 'the first launch', 'a few books']) {
      testWidgets('of $page have the Tab key one after the other', (tester) async {
        // The tabs stand at the right, after both.
        const size = Size(844, 600);
        setLargeText(tester, size, const Locale('en'), scale: 1);
        final feature = foldDown(size);
        tester.view.displayFeatures = [feature];
        await pages[page]!(PageRun(tester, const Locale('en')));

        final rects = await focused(tester);
        // -1 is the left half, 1 the right one.
        final sides = [for (final rect in rects) (rect.left - feature.bounds.left).sign];
        expect(sides.toSet(), {-1, 1});
        expect(sides, [...sides]..sort(), reason: '$rects');
      });
    }

    testWidgets('of the library are read one after the other', (tester) async {
      final semantics = tester.ensureSemantics();
      const size = Size(852, 883);
      setLargeText(tester, size, const Locale('en'), scale: 1);
      tester.view.displayFeatures = [foldDown(size)];
      await pages['a few books']!(PageRun(tester, const Locale('en')));

      final read = [
        for (final node in tester.semantics.simulatedAccessibilityTraversal())
          '${node.label} ${node.tooltip}',
      ];
      int place(String text) => read.indexWhere((label) => label.contains(text));
      expect(place('Continue'), greaterThan(-1));
      expect(place('Other books'), greaterThan(place('Continue')), reason: '$read');
      expect(place('Add a book'), greaterThan(place('Continue')), reason: '$read');
      semantics.dispose();
    });
  });

  group('the list of voices keeps its place', () {
    /// The place in the list of the first voice that is seen.
    int first(WidgetTester tester) => voices.indexWhere((voice) {
      final row = find.descendant(
        of: find.byType(VoiceList),
        matching: find.text(voice.name(Localization.of(tester.element(find.byType(VoiceList))))),
      );
      final middle = tester.getRect(row).center;
      return clipsOf(tester, tester.renderObject(row)).every((clip) => clip.contains(middle));
    });

    for (final (what, size, feature) in [
      ('across', const Size(852, 600), foldAcross(const Size(852, 600), y: 330)),
      ('across', const Size(411, 800), foldAcross(const Size(411, 800))),
      ('down', const Size(590, 710), foldDown(const Size(590, 710))),
    ]) {
      testWidgets('when a fold $what begins and ends at $size', (tester) async {
        setLargeText(tester, size, const Locale('en'), scale: 1);
        await pages['the voices']!(PageRun(tester, const Locale('en')));
        await tester.drag(find.text('Vera').first, const Offset(0, -340));
        await settle(tester);
        final before = first(tester);
        expect(before, greaterThan(0));

        tester.view.displayFeatures = [feature];
        await settle(tester);
        // In two columns the one before it may stand at its left.
        expect(first(tester), anyOf(before, before.isOdd ? before - 1 : before));

        tester.view.displayFeatures = const [];
        await settle(tester);
        expect(first(tester), before);
      });
    }
  });

  for (final (page, button) in const [
    ('the download', 'Add a book'),
    ('a book to check', 'Add to library'),
  ]) {
    testWidgets('the button of $page stands below a fold that runs across', (tester) async {
      const size = Size(883, 852);
      setLargeText(tester, size, const Locale('en'), scale: 1);
      tester.view.displayFeatures = [foldAcross(size)];
      await pages[page]!(PageRun(tester, const Locale('en')));

      expect(tester.getRect(find.text(button)).top, greaterThan(size.height / 2));
      expectInView(tester, find.text(button));
    });
  }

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
}
