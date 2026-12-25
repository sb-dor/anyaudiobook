import 'package:anyaudiobook/voices/widgets/voice_list.dart';
import 'package:flutter/foundation.dart' show LicenseRegistry;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ui/ui.dart' show AppColorsContext;

import '../helpers/fake_voice_download.dart';
import '../helpers/folds.dart';
import '../helpers/fonts.dart';
import '../helpers/pages.dart';
import '../helpers/sizes.dart';

/// A phone on its side, the camera at the left or at the right, with the bar of the gestures.
const List<FakeViewPadding> _sideways = [
  FakeViewPadding(left: 48, top: 24, bottom: 24),
  FakeViewPadding(right: 48, top: 24, bottom: 24),
];

/// The pages that scroll, and are longer than a phone on its side is high.
const List<String> _long = [
  'the empty library',
  'many books',
  'details',
  'the languages',
  'the chapters',
  'the voices of a book',
  'the first launch',
  'the voices',
  'a book to check',
  'a download with VoiceDownloadProblem.noSpace',
  'the terms',
  'the notes',
  'a note to edit',
];

void main() {
  setUpAll(loadAppFonts);
  setUp(useOneLicence);
  tearDown(LicenseRegistry.reset);

  for (final size in const [Size(640, 360), Size(915, 412)]) {
    group('on its side at ${size.width.round()}x${size.height.round()}', () {
      for (final MapEntry(key: page, value: open) in pages.entries) {
        testWidgets('the camera covers nothing of $page', (tester) async {
          for (final insets in _sideways) {
            for (final (locale, scale) in textSettings) {
              final reason = 'in $locale, text $scale, $insets';
              setLargeText(tester, size, locale, scale: scale);
              tester.view
                ..padding = insets
                ..viewPadding = insets;
              await open(PageRun(tester, locale));
              expect(tester.takeException(), isNull, reason: reason);
              expectClearOfInsets(
                tester,
                EdgeInsets.fromLTRB(insets.left, 0, insets.right, 0),
                reason: reason,
              );
            }
          }
        });
      }
    });
  }

  for (final (side, insets) in const [
    ('left', FakeViewPadding(left: 48, top: 24, bottom: 24)),
    ('right', FakeViewPadding(right: 48, top: 24, bottom: 24)),
  ]) {
    testWidgets('the footer of the first launch reaches the edge beside a camera at the $side', (
      tester,
    ) async {
      setLargeText(tester, const Size(640, 360), const Locale('en'));
      tester.view
        ..padding = insets
        ..viewPadding = insets;
      await PageRun(
        tester,
        const Locale('en'),
      ).start(firstLaunch: true, voices: FakeVoiceDownloadRepository());

      final colors = tester.element(find.byType(VoiceList)).colors;
      final footer = tester.getRect(
        find.byWidgetPredicate(
          (widget) =>
              widget is DecoratedBox &&
              widget.decoration ==
                  BoxDecoration(
                    color: colors.surface,
                    border: Border(top: BorderSide(color: colors.line)),
                  ),
        ),
      );
      expect((footer.left, footer.right, footer.bottom), (0, 640, 360));
    });
  }

  testWidgets('a sheet beside the camera has the same space at both of its sides', (tester) async {
    setLargeText(tester, const Size(932, 415), const Locale('en'), scale: 1);
    const insets = FakeViewPadding(left: 48, top: 24, bottom: 24);
    tester.view
      ..padding = insets
      ..viewPadding = insets;
    await pages['the voices of a book']!(PageRun(tester, const Locale('en')));

    final sheet = tester.getRect(
      find.descendant(of: find.byType(BottomSheet), matching: find.byType(Material)).first,
    );
    final voices = tester.getRect(find.byType(VoiceList));
    expect(voices.left - sheet.left, sheet.right - voices.right);
    expect(sheet.left, greaterThanOrEqualTo(48));
  });

  for (final size in const [Size(640, 360), Size(412, 700)]) {
    for (final page in _long) {
      testWidgets('$page scrolls behind the bar of the gestures at ${size.width.round()}', (
        tester,
      ) async {
        setLargeText(tester, size, const Locale('en'), scale: 1);
        const insets = FakeViewPadding(top: 24, bottom: 24);
        tester.view
          ..padding = insets
          ..viewPadding = insets;
        await pages[page]!(PageRun(tester, const Locale('en')));

        // The scroll views on top that reach the end of the window must do so to its edge, and what
        // is last in them ends above the bar.
        final views = [
          for (final element in find.byType(Scrollable).evaluate())
            if (isOnTop(element) &&
                (element.widget as Scrollable).axisDirection == AxisDirection.down)
              (element as StatefulElement).state as ScrollableState,
        ];
        final long = [
          for (final view in views)
            if (view.position.maxScrollExtent > 0) view,
        ];
        for (final view in long) {
          final box = view.context.findRenderObject()! as RenderBox;
          final rect = box.localToGlobal(Offset.zero) & box.size;
          if (rect.bottom < size.height - 60) continue;
          expect(rect.bottom, size.height, reason: '$rect');
          // To the end: a list learns its length on the way.
          for (var i = 0; i < 20; i++) {
            view.position.jumpTo(view.position.maxScrollExtent);
            await tester.pump();
          }
          for (final (thing, what) in visibleThings(tester, test: isOnTop)) {
            if (!rect.contains(thing.center)) continue;
            expect(thing.bottom, lessThanOrEqualTo(size.height - 24), reason: what);
          }
        }
      });
    }
  }
}
