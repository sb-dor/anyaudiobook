import 'dart:ui' show DisplayFeature;

import 'package:anyaudiobook/narration/data/book_narrator.dart';
import 'package:flutter_bloc/flutter_bloc.dart' show Bloc;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../helpers/book_text.dart';
import '../../helpers/fake_listening.dart';
import '../../helpers/fonts.dart';
import '../../helpers/player.dart';
import '../../helpers/pump_app.dart';
import '../../helpers/sizes.dart';

void main() {
  setUpAll(loadAppFonts);

  late PlayerHarness player;
  setUp(() => player = PlayerHarness());

  group('by the size of the window', () {
    for (final size in const [
      Size(360, 640),
      Size(390, 844),
      Size(466, 678),
      Size(844, 390),
      Size(669, 951),
      Size(820, 1180),
    ]) {
      testWidgets('$size shows the text only', (tester) async {
        await player.open(tester, size);
        expect(playerChapters, findsNothing);
        expect(playerNotes, findsNothing);
        expect(playerPaneSwitch, findsNothing);
        expect(find.byTooltip('Back'), findsOneWidget);
        final button = tester.getCenter(playerPlay);
        if (size.height < 700 && size.width >= 440) {
          expect(button.dx, greaterThan(tester.getRect(playerText).right));
        } else {
          expect(button.dy, greaterThan(tester.getRect(playerText).bottom));
          expect(button.dx, closeTo(size.width / 2, 1));
        }
      });
    }

    testWidgets('(951, 669): the text, the pane, and the buttons at the right edge', (
      tester,
    ) async {
      await player.open(tester, const Size(951, 669));
      expect(tester.getRect(playerText).right, lessThanOrEqualTo(476));
      expect(tester.getRect(playerNotes).left, greaterThanOrEqualTo(475));
      expect(tester.getRect(playerNotes).right, lessThanOrEqualTo(859));
      expect(tester.getRect(playerPlay).left, greaterThan(859));
      // The time and the tools are under the pane.
      expect(
        tester.getRect(find.text('Speed')).top,
        greaterThan(tester.getRect(playerNotes).bottom - 1),
      );
      expect(tester.getCenter(find.text('Speed')).dx, inInclusiveRange(475, 859));
      expect(find.byTooltip('Back'), findsOneWidget);
    });

    testWidgets('(832, 750): the text, and the pane with the buttons under it', (tester) async {
      await player.open(tester, const Size(832, 750));
      expect(tester.getRect(playerText).right, lessThanOrEqualTo(416));
      expect(tester.getRect(playerNotes).left, greaterThanOrEqualTo(416));
      expect(tester.getCenter(playerPlay).dx, closeTo(416 + 208, 1));
      expect(tester.getRect(playerPlay).top, greaterThan(tester.getRect(playerNotes).bottom));
      // The text goes down to the edge.
      expect(tester.getRect(playerText).bottom, 750);
    });

    for (final (size, left, right) in const [
      (Size(1180, 820), 272.0, 300.0),
      (Size(1440, 900), 288.0, 340.0),
    ]) {
      testWidgets('$size: the chapters, the text with the buttons, the notes', (tester) async {
        await player.open(tester, size);
        expect(playerPaneSwitch, findsNothing);
        expect(tester.getRect(playerChapters).right, closeTo(left, 1));
        expect(tester.getRect(playerText).left, closeTo(left, 1));
        expect(tester.getRect(playerText).right, closeTo(size.width - right, 1));
        expect(tester.getRect(playerNotes).left, closeTo(size.width - right, 1));
        expect(tester.getRect(playerPlay).top, greaterThan(tester.getRect(playerText).bottom));
        expect(
          tester.getCenter(playerPlay).dx,
          closeTo((left + size.width - right) / 2, 1),
          reason: 'the buttons are under the text',
        );
        expect(find.text('Chapters'), findsOneWidget);
        expect(find.text('Notes in this chapter'), findsOneWidget);
        expect(find.text('No notes in this chapter yet'), findsOneWidget);
        // The way back is over the playerChapters, and only there.
        expect(tester.getCenter(find.byTooltip('Back')).dx, lessThan(left));
      });
    }

    testWidgets('lines of the text are not longer than 600 in the widest window', (tester) async {
      player.listening.books[1] = bookOf([
        [List.filled(200, 'word').join(' ')],
      ]);
      await player.open(tester, const Size(2400, 1200));
      expect(bookTextRect(tester, List.filled(200, 'word').join(' '))!.width, lessThan(601));
    });

    testWidgets('the insets are kept by the pane that touches the edge, once', (tester) async {
      setWindow(tester, const Size(951, 669));
      tester.view.padding = const FakeViewPadding(top: 20, bottom: 21, right: 84);
      await player.open(tester, const Size(951, 669));
      final strip = tester.getRect(playerPlay);
      expect(strip.right, lessThanOrEqualTo(951));
      expect(tester.getRect(playerNotes).right, closeTo(951 - 92, 1));
      expect(tester.getRect(playerText).right, closeTo(475.5, 1));

      setWindow(tester, const Size(1180, 820));
      tester.view.padding = const FakeViewPadding(top: 24, bottom: 20, left: 40, right: 40);
      await settle(tester);
      expect(tester.getRect(playerText).left, closeTo(272 + 40, 1));
      expect(tester.getRect(playerText).right, closeTo(1180 - 300 - 40, 1));
      expect(tester.takeException(), isNull);
    });
  });

  testWidgets('a strip within a wide inset takes nothing more from the pane', (tester) async {
    tester.view.padding = const FakeViewPadding(right: 84, bottom: 21);
    await player.open(tester, const Size(951, 669));
    expect(tester.getRect(playerNotes).right, closeTo(951 - 92, 1));
    expect(tester.getRect(playerPaneSwitch).left, closeTo(475.5 + 24, 1));
  });

  for (final (what, size) in const [('closed', Size(466, 678)), ('open', Size(951, 669))]) {
    // The camera, the clock and the Wi-Fi sign end 157 below the top of the edge of the closed Duo.
    testWidgets('every button is clear of the clock of the $what Duo', (tester) async {
      tester.view.padding = const FakeViewPadding(right: 84, bottom: 21);
      await player.open(tester, size);
      final buttons = [
        for (final name in const [
          'Previous paragraph',
          'Previous sentence',
          'Next sentence',
          'Next paragraph',
          'Note',
          'Save place',
        ])
          tester.getRect(find.bySemanticsLabel(name)),
        tester.getRect(playerPlay),
      ];
      for (final button in buttons) {
        expect(button.top, greaterThanOrEqualTo(157));
        expect(button.bottom, lessThanOrEqualTo(size.height - 21));
        expect(button.left, greaterThanOrEqualTo(size.width - 92));
      }
    });
  }

  group('with a fold', () {
    for (final (what, size, fold) in foldedWindows) {
      testWidgets('$what, the parts keep to their sides', (tester) async {
        await player.open(tester, size, fold: fold);
        final bounds = fold.bounds;
        if (bounds.width > bounds.height) {
          expect(tester.getRect(playerText).bottom, lessThanOrEqualTo(bounds.top));
          expect(tester.getRect(playerPlay).top, greaterThanOrEqualTo(bounds.bottom));
          expect(find.text('Speed'), findsOneWidget);
          expect(playerNotes, findsNothing);
        } else {
          expect(tester.getRect(playerText).right, lessThanOrEqualTo(bounds.left));
          expect(tester.getRect(playerNotes).left, greaterThanOrEqualTo(bounds.right));
          expect(tester.getRect(playerPlay).left, greaterThanOrEqualTo(bounds.right));
        }
        expectAtVoice(tester, 101);
      });
    }

    testWidgets('the buttons are large where there is room', (tester) async {
      await player.open(tester, const Size(411, 960), fold: foldedWindows.first.$3);
      expect(tester.getSize(playerPlay), const Size.square(85));
      await tester.pumpWidget(const SizedBox());
      await player.open(
        tester,
        const Size(669, 951),
        fold: halfOpenFold(const Rect.fromLTWH(0, 475, 669, 0)),
      );
      expect(tester.getSize(playerPlay), const Size.square(110));
    });

    testWidgets('that opens and closes, the voice stays in sight', (tester) async {
      await player.open(tester, const Size(832, 750));
      player.narrator.show(101, NarrationStatus.playing);
      await settle(tester);
      final calls = player.narrator.calls.length;
      final state = tester.state(playerText);
      for (final features in [
        [halfOpenFold(const Rect.fromLTWH(416, 0, 0, 750))],
        <DisplayFeature>[],
        [halfOpenFold(const Rect.fromLTWH(0, 375, 832, 0))],
        <DisplayFeature>[],
      ]) {
        tester.view.displayFeatures = features;
        await settle(tester);
        expect(tester.state(playerText), same(state));
        expectAtVoice(tester, 101);
      }
      expect(player.narrator.calls.length, calls);
    });
  });

  group('from one layout to another', () {
    const open951 = Size(951, 669);
    const closed = Size(466, 678);

    testWidgets('while the voice reads, nothing is sent and its sentence stays in view', (
      tester,
    ) async {
      await player.open(tester, open951);
      player.narrator.show(101, NarrationStatus.playing);
      await settle(tester);
      final state = tester.state(playerText);
      final events = PlayerEvents();
      final observer = Bloc.observer;
      Bloc.observer = events;
      addTearDown(() => Bloc.observer = observer);
      for (final size in const [closed, open951, Size(1180, 820), Size(820, 1180), open951]) {
        setWindow(tester, size);
        await settle(tester);
        expect(tester.state(playerText), same(state));
        expectAtVoice(tester, 101, reason: '$size');
      }
      expect(events.sent, isEmpty);
      expect(player.narrator.state.status, NarrationStatus.playing);
    });

    testWidgets('the place the listener scrolled to stays in view', (tester) async {
      await player.open(tester, open951);
      await tester.drag(playerText, const Offset(0, -900));
      await settle(tester);
      int first() {
        final top = tester.getRect(playerText).top + 18;
        return Iterable<int>.generate(240)
            .firstWhere((s) => (bookTextRect(tester, 'Sentence $s.')?.top ?? -1) >= top);
      }

      final seen = first();
      expect(seen, greaterThan(101));
      for (final size in const [closed, open951, Size(1180, 820), Size(820, 1180), open951]) {
        setWindow(tester, size);
        await settle(tester);
        expect(first(), closeTo(seen, 1), reason: '$size');
        expect(find.text('Back to the voice'), findsOneWidget);
      }
    });

    testWidgets('the choice of the pane stays', (tester) async {
      await player.open(tester, open951);
      expect(playerNotes, findsOneWidget);
      await tester.tap(find.text('Chapters'));
      await settle(tester);
      expect(playerNotes, findsNothing);
      for (final size in const [closed, Size(1180, 820), Size(832, 750)]) {
        setWindow(tester, size);
        await settle(tester);
      }
      expect(playerChapters, findsOneWidget);
      expect(playerNotes, findsNothing);
    });
  });
}
