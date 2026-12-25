import 'dart:math' as math;
import 'dart:ui' show DisplayFeature;

import 'package:anyaudiobook/narration/data/book_narrator.dart';
import 'package:anyaudiobook/voice_download/bloc/voice_download_bloc.dart';
import 'package:flutter_bloc/flutter_bloc.dart' show Bloc;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'book_text.dart';
import 'fake_saved_places.dart';
import 'fonts.dart';
import 'in_view.dart';
import 'player.dart';
import 'sizes.dart';

// The tests here take long. They are run in several files, for a language or a size of text each:
// files run side by side.

const List<double> _scales = <double>[1, 1.3, 1.5];

const String _longPlace = 'Гостиница стояла у самой дороги, и свет в её окнах был виден издалека.';

/// Tests that every part of the player fits in every layout, without the voices and with them.
void testPlayerFits(Locale locale) {
  setUpAll(loadAppFonts);

  late PlayerHarness player;
  setUp(() => player = PlayerHarness());

  for (final scale in _scales) {
    for (final (what, size, fold) in <(String, Size, DisplayFeature?)>[
      ('', const Size(951, 669), null),
      ('', const Size(832, 750), null),
      ('', const Size(800, 480), null),
      ('', const Size(669, 951), null),
      ('', const Size(1100, 700), null),
      ('', const Size(1180, 820), null),
      ('', const Size(1440, 900), null),
      ...foldedWindows,
    ]) {
      testWidgets('$size $what in $locale at $scale, without the voices and with them', (
        tester,
      ) async {
        final semantics = tester.ensureSemantics();
        player.voices.directory = null;
        player.places.places[3] = savedPlace(3, quote: _longPlace);
        setLargeText(tester, size, locale, scale: scale);
        await player.open(tester, size, fold: fold);
        expect(tester.takeException(), isNull);
        expect(playerPlay, findsNothing);
        if (fold != null) expectClearOf(tester, fold.bounds);
        expect(tester.getSize(playerText).height, greaterThan(60));

        player.voices.directory = '/voices';
        player.dependencies.voiceDownloadBloc.add(const VoiceDownloadEvent.check());
        await settle(tester);
        expect(playerPlay, findsOneWidget);
        await _check(player, tester, fold?.bounds, ru: locale.languageCode == 'ru');
        semantics.dispose();
      });
    }
  }
}

/// Looks at every part of the player that is open in [tester], with [fold].
Future<void> _check(
  PlayerHarness player,
  WidgetTester tester,
  Rect? fold, {
  required bool ru,
}) async {
  Future<void> look() async {
    expect(tester.takeException(), isNull);
    expectWholeWords(tester);
    if (fold != null) expectClearOf(tester, fold);
    await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
    await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
  }

  final hasPane = tester.any(playerPaneSwitch);
  // Down the middle of a small window the halves are narrow.
  final hasFoldDown = fold != null && fold.height > fold.width;
  await look();
  if (hasFoldDown) expectPaneWhole(tester, ru: ru, reason: 'the notes');
  for (final label
      in ru
          ? ['Предыдущий абзац', 'Слушать', 'Следующий абзац']
          : ['Previous paragraph', 'Play', 'Next paragraph']) {
    expectInView(tester, find.bySemanticsLabel(label));
  }
  for (final label in ru ? ['Заметка', 'Сохранить место'] : ['Note', 'Save place']) {
    final tool = find.bySemanticsLabel(label);
    // The strip at the right scrolls where it is too low for all that stands in it.
    if (tester.view.physicalSize.height / tester.view.devicePixelRatio < 508) {
      await tester.ensureVisible(tool);
      await settle(tester);
    }
    expectInView(tester, tool);
  }
  if (tester.any(playerPaneSwitch)) {
    await tester.tap(find.text(ru ? 'Главы' : 'Chapters'));
    await settle(tester);
    await look();
    if (hasFoldDown) expectPaneWhole(tester, ru: ru, reason: 'the chapters');
  }
  player.narrator.show(101, NarrationStatus.failed);
  await settle(tester);
  await look();
  // The chapters are in sight, or a button away.
  final contents = find.bySemanticsLabel(
    ru ? 'Главы и сохранённые места' : 'Chapters and saved places',
  );
  if (hasPane || tester.any(playerChapters)) {
    expect(contents, findsNothing);
  } else {
    expectInView(tester, contents);
    await tester.tap(contents);
    await settle(tester);
    await look();
    expectInView(tester, find.descendant(of: playerChapters, matching: find.text('Chapter 26')));
    await tester.tap(find.text(ru ? 'Сохранённые места' : 'Saved places'));
    await settle(tester);
    await look();
    // In half of a low window only its first lines are.
    expect(find.text(_longPlace).hitTestable(at: Alignment.topLeft), findsOneWidget);
    await tester.tap(find.byTooltip(ru ? 'Закрыть' : 'Close'));
    await settle(tester);
  }
  for (final sheet in ru ? ['Таймер', 'Нора'] : ['Timer', 'Nora']) {
    await tester.tap(find.text(sheet));
    await settle(tester);
    expect(tester.takeException(), isNull);
    if (fold != null) expectClearOf(tester, fold);
    await tester.tap(find.byTooltip(ru ? 'Закрыть' : 'Close'));
    await settle(tester);
  }
}

/// Tests that a fold down a window, anywhere near its middle, leaves every button whole. A fold in the
/// middle itself is among [foldedWindows].
void testPlayerWithFoldAnywhere(Locale locale) {
  setUpAll(loadAppFonts);

  late PlayerHarness player;
  setUp(() => player = PlayerHarness());

  final ru = locale.languageCode == 'ru';
  for (final scale in _scales) {
    for (final size in const [...smallFoldables, Size(844, 390), Size(951, 669), Size(832, 750)]) {
      testWidgets('a fold down $size anywhere leaves every button whole, in $locale at $scale', (
        tester,
      ) async {
        final semantics = tester.ensureSemantics();
        setLargeText(tester, size, locale, scale: scale);
        await player.open(tester, size);
        for (final percent in const [35, 40, 45, 55, 60, 65]) {
          final bounds = Rect.fromLTWH(size.width * percent / 100, 0, 0, size.height);
          tester.view.displayFeatures = [halfOpenFold(bounds)];
          await settle(tester);
          for (final pane in ru ? ['Главы', 'Заметки'] : ['Chapters', 'Notes']) {
            await tester.tap(find.descendant(of: playerPaneSwitch, matching: find.text(pane)));
            await settle(tester);
            final reason = '$pane, the fold at $percent %';
            expect(tester.takeException(), isNull, reason: reason);
            // A heading of the book in a column of 150 px goes on in the next line.
            expectWholeWords(tester, exceptIn: playerText);
            expectClearOf(tester, bounds);
            await expectLater(tester, meetsGuideline(androidTapTargetGuideline), reason: reason);
            expectPaneWhole(tester, ru: ru, reason: reason);
          }
        }
        semantics.dispose();
      });
    }
  }
}

/// Tests that nothing overflows and the voice stays in sight while a window is dragged through every
/// size, or a fold through a window, with the text at [scale].
void testPlayerDragged(double scale) {
  setUpAll(loadAppFonts);

  late PlayerHarness player;
  setUp(() => player = PlayerHarness());

  group('a window dragged through every size', () {
    for (final (what, sizes) in [
      ('width', [for (var w = 320.0; w <= 1500; w += 9) Size(w, 800)]),
      ('width of a low window', [for (var w = 320.0; w <= 1500; w += 9) Size(w, 560)]),
      ('width of a very low window', [for (var w = 320.0; w <= 1500; w += 9) Size(w, 400)]),
      ('height', [for (var h = 320.0; h <= 1100; h += 9) Size(1200, h)]),
      ('height of a half', [for (var h = 320.0; h <= 1100; h += 9) Size(900, h)]),
      // The library, which is built below the player, does not fit a window much lower than this.
      ('corner', [for (var w = 420.0; w <= 1500; w += 9) Size(w, w * .64)]),
    ]) {
      testWidgets('by its $what at $scale overflows nowhere and keeps the voice in sight', (
        tester,
      ) async {
        setLargeText(tester, sizes.first, const Locale('ru'), scale: scale);
        await player.open(tester, sizes.first);
        player.narrator.show(101, NarrationStatus.playing);
        await settle(tester);
        final events = PlayerEvents();
        final observer = Bloc.observer;
        Bloc.observer = events;
        addTearDown(() => Bloc.observer = observer);
        final state = tester.state(playerText);
        for (final size in [...sizes, ...sizes.reversed]) {
          tester.view.physicalSize = size;
          await tester.pump();
          expect(tester.takeException(), isNull, reason: '$size');
          expect(tester.state(playerText), same(state), reason: '$size');
          await tester.pump();
          final view = tester.getRect(playerText);
          final rect = bookTextRect(tester, 'Sentence 101.');
          expect(rect, isNotNull, reason: '$size');
          expect(
            rect!.top,
            // In a text lower than three lines, on the first or the second one.
            inInclusiveRange(view.top, view.top + math.max(48, view.height / 3)),
            reason: '$size',
          );
        }
        expect(events.sent, isEmpty);
      });
    }
  });

  testWidgets('a fold anywhere between a third and two thirds, at $scale', (tester) async {
    setLargeText(tester, const Size(832, 750), const Locale('ru'), scale: scale);
    await player.open(tester, const Size(832, 750));
    for (final size in const [Size(832, 750), Size(951, 669), Size(669, 951), Size(411, 960)]) {
      for (var part = .35; part <= .65; part += .05) {
        for (final bounds in [
          // Down a window as narrow as a phone there is no room for two halves.
          if (size.width > 600) Rect.fromLTWH(size.width * part, 0, 0, size.height),
          Rect.fromLTWH(0, size.height * part, size.width, 0),
        ]) {
          tester.view.physicalSize = size;
          tester.view.displayFeatures = [halfOpenFold(bounds)];
          await settle(tester);
          expect(tester.takeException(), isNull, reason: '$size, $bounds');
          expectWholeWords(tester);
          expectClearOf(tester, bounds);
          expectAtVoice(tester, 101, reason: '$size, $bounds');
        }
      }
    }
  });
}
