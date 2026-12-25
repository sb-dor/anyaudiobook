import 'package:anyaudiobook/_core/navigation/app_navigator.dart';
import 'package:anyaudiobook/_core/navigation/app_pages.dart';
import 'package:anyaudiobook/initialization/models/dependencies.dart';
import 'package:anyaudiobook/library/widgets/library_screen.dart';
import 'package:anyaudiobook/listening/models/listening_book.dart';
import 'package:anyaudiobook/listening/models/sleep_timer.dart';
import 'package:anyaudiobook/listening/widgets/book_text_view.dart';
import 'package:anyaudiobook/listening/widgets/listening_screen.dart';
import 'package:anyaudiobook/narration/data/book_narrator.dart';
import 'package:anyaudiobook/narration/data/sound_session.dart';
import 'package:anyaudiobook/settings/models/app_settings.dart';
import 'package:anyaudiobook/voice_download/widgets/voice_download_screen.dart';
import 'package:flutter/semantics.dart' show SemanticsData;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ui/ui.dart' show AppColors;

import '../../helpers/book_text.dart';
import '../../helpers/fake_library.dart';
import '../../helpers/fake_listening.dart';
import '../../helpers/fake_voice_download.dart';
import '../../helpers/fonts.dart';
import '../../helpers/pump_app.dart';
import '../../helpers/sizes.dart';

const Size _phone = Size(390, 844);

void main() {
  setUpAll(loadAppFonts);

  late FakeNarrator narrator;
  late FakeListeningRepository listening;
  late FakeSoundSession sound;
  late FakeVoiceDownloadRepository voices;
  late Dependencies dependencies;

  setUp(() {
    narrator = FakeNarrator();
    sound = FakeSoundSession();
    listening = FakeListeningRepository([listeningBook(1, chapters: 12, place: 5)]);
    voices = FakeVoiceDownloadRepository(directory: '/voices');
  });

  Future<void> open(
    WidgetTester tester, {
    int book = 1,
    bool play = false,
    Size? window = _phone,
    AppSettings settings = const AppSettings.defaults(),
  }) async {
    if (window != null) setWindow(tester, window);
    dependencies = await pumpApp(
      tester,
      library: FakeLibraryRepository([libraryBook(1)]),
      settings: settings,
      voices: voices,
      narrator: narrator,
      listening: listening,
      sound: sound,
    );
    AppNavigator.rootOf(tester.element(find.byType(LibraryScreen)))!
        .show(ListeningPage(book, play: play));
    await settle(tester);
  }

  Future<void> tap(WidgetTester tester, String label) async {
    await tester.tap(find.bySemanticsLabel(label));
    await tester.pump();
    await tester.pump();
  }

  /// The voice reads [sentence] aloud.
  Future<void> read(WidgetTester tester, int sentence) async {
    narrator.show(sentence, NarrationStatus.playing);
    await tester.pump();
    await tester.pump();
  }

  final ring = find.byType(CircularProgressIndicator);

  group('the book', () {
    testWidgets('opens paused at its place, with its chapter; the button plays and pauses', (
      tester,
    ) async {
      await open(tester);
      expect(find.text('Emma'), findsOneWidget);
      expect(find.text('Chapter 2 of 12'), findsOneWidget);
      expect(narrator.state, const NarrationState(sentence: 5, status: NarrationStatus.paused));
      expect(bookTextOn(tester, AppColors.light.spokenBackground), ['Sentence 5.']);

      await tap(tester, 'Play');
      expect(narrator.state.status, NarrationStatus.preparing);
      await tap(tester, 'Pause');
      expect(narrator.state.status, NarrationStatus.paused);
      expect(find.bySemanticsLabel('Play'), findsOneWidget);
    });

    testWidgets('"Start listening" plays at once', (tester) async {
      await open(tester, play: true);
      expect(narrator.state, const NarrationState(sentence: 5, status: NarrationStatus.preparing));
      expect(listening.opened, [1]);
    });

    testWidgets('goes on reading when the page is left', (tester) async {
      await open(tester, play: true);
      await tester.tap(find.byTooltip('Back'));
      await settle(tester);
      expect(find.byType(ListeningScreen), findsNothing);
      expect(narrator.state.status, NarrationStatus.preparing);
    });

    testWidgets('that does not open can be tried again', (tester) async {
      await open(tester, book: 2);
      expect(find.text('Something went wrong'), findsOneWidget);
      listening.books[2] = listeningBook(2, title: 'Persuasion');
      await tester.tap(find.text('Try again'));
      await settle(tester);
      expect(find.text('Something went wrong'), findsNothing);
      expect(find.text('Persuasion'), findsOneWidget);
    });

    testWidgets('a tap on a sentence jumps to it', (tester) async {
      await open(tester);
      await tapBookText(tester, 'Sentence 7.');
      await settle(tester);
      expect(narrator.calls, contains('jumpTo 7'));
      expect(bookTextOn(tester, AppColors.light.spokenBackground), ['Sentence 7.']);
    });
  });

  testWidgets('a new sentence does not build the header again, only the chapter in it', (
    tester,
  ) async {
    await open(tester);
    await read(tester, 4);
    var built = 0;
    final header = find
        .ancestor(of: find.text('Emma'), matching: find.byType(Row))
        .evaluate()
        .first;
    debugOnRebuildDirtyWidget = (element, _) {
      var isAbove = element == header;
      header.visitAncestorElements((above) {
        isAbove = isAbove || above == element;
        return !isAbove;
      });
      if (isAbove) built++;
    };
    addTearDown(() => debugOnRebuildDirtyWidget = null);
    await read(tester, 5);
    await read(tester, 6);
    await read(tester, 8);
    debugOnRebuildDirtyWidget = null;
    expect(built, 0);
    expect(find.text('Chapter 3 of 12'), findsOneWidget);
  });

  group('the buttons', () {
    for (final (what, window) in const [
      ('at the bottom', _phone),
      ('on a small phone', Size(360, 640)),
      ('in the strip', Size(466, 678)),
      ('in the low strip', Size(844, 390)),
    ]) {
      testWidgets('$what move by sentence and by paragraph', (tester) async {
        await open(tester, window: window);
        for (final (label, sentence) in const [
          ('Next sentence', 6),
          ('Next paragraph', 8),
          ('Previous sentence', 7),
          ('Previous paragraph', 6),
        ]) {
          await tap(tester, label);
          expect(narrator.state.sentence, sentence, reason: label);
        }
      });
    }

    testWidgets('ten quick taps on Next go ten sentences on, and no ring flashes', (tester) async {
      await open(tester);
      await read(tester, 5);
      for (var i = 0; i < 10; i++) {
        await tap(tester, 'Next sentence');
        await tester.pump(const Duration(milliseconds: 120));
        expect(ring, findsNothing);
      }
      expect(narrator.state.sentence, 15);
      expect(bookTextOn(tester, AppColors.light.spokenBackground), ['Sentence 15.']);
      // The voice begins as soon as the narrator lets it after a jump.
      await tester.pump(quietAfterJump);
      expect(ring, findsNothing);
      narrator.sound();
      await settle(tester);
      expect(ring, findsNothing);
    });

    testWidgets('a wait of over 0.3 s shows the ring, and Pause works during it', (tester) async {
      await open(tester);
      await tap(tester, 'Play');
      await tester.pump(const Duration(milliseconds: 250));
      expect(ring, findsNothing);
      await tester.pump(const Duration(milliseconds: 100));
      expect(ring, findsOneWidget);
      await tap(tester, 'Pause');
      expect(narrator.state.status, NarrationStatus.paused);
      expect(ring, findsNothing);
    });

    testWidgets('a long wait after a jump shows the ring too, until the voice begins', (
      tester,
    ) async {
      await open(tester);
      await read(tester, 5);
      await tap(tester, 'Next sentence');
      await tester.pump(const Duration(milliseconds: 650));
      expect(ring, findsOneWidget);
      narrator.sound();
      await tester.pump();
      await tester.pump();
      expect(ring, findsNothing);
    });

    testWidgets('a voice that runs dry by itself is waited for 0.3 s, not longer', (tester) async {
      await open(tester);
      await read(tester, 5);
      // The narrator tells of the next sentence and of the wait in one.
      narrator.show(6, NarrationStatus.preparing);
      await tester.pump();
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 250));
      expect(ring, findsNothing);
      await tester.pump(const Duration(milliseconds: 100));
      expect(ring, findsOneWidget);
      // One sentence cannot be spoken: the wait is still the same.
      narrator.show(7, NarrationStatus.preparing);
      await tester.pump();
      await tester.pump();
      expect(ring, findsOneWidget);
    });

    testWidgets('so is Play at the end of the book, and after a jump while paused', (tester) async {
      Future<void> expectRingAfterPlay() async {
        await tap(tester, 'Play');
        await tester.pump(const Duration(milliseconds: 350));
        expect(ring, findsOneWidget);
        await tap(tester, 'Pause');
      }

      await open(tester);
      narrator.show(47, NarrationStatus.finished);
      await tester.pump();
      await tester.pump();
      await expectRingAfterPlay();
      await tap(tester, 'Next sentence');
      await expectRingAfterPlay();
    });

    testWidgets('a jump during a wait begins it anew', (tester) async {
      await open(tester);
      await tap(tester, 'Play');
      await tester.pump(const Duration(milliseconds: 250));
      await tap(tester, 'Next sentence');
      await tester.pump(const Duration(milliseconds: 550));
      expect(ring, findsNothing);
      await tester.pump(const Duration(milliseconds: 100));
      expect(ring, findsOneWidget);
    });

    testWidgets('a screen reader finds the wait in the button, without being told of it', (
      tester,
    ) async {
      final semantics = tester.ensureSemantics();
      await open(tester);
      SemanticsData button() =>
          tester.getSemantics(find.bySemanticsLabel('Pause')).getSemanticsData();
      await tap(tester, 'Play');
      expect(button().value, isEmpty);
      await tester.pump(const Duration(milliseconds: 350));
      expect(button().value, 'Getting the voice ready');
      expect(button().flagsCollection.isLiveRegion, isFalse);
      expect(tester.takeAnnouncements(), isEmpty);
      narrator.sound();
      await tester.pump();
      await tester.pump();
      expect(button().value, isEmpty);
      semantics.dispose();
    });

    testWidgets('a call pauses the voice, and Pause then keeps it from going on', (tester) async {
      await open(tester);
      await tap(tester, 'Play');
      narrator.sound();
      sound.interrupt(SoundInterruption.began);
      await settle(tester);
      expect(narrator.state.status, NarrationStatus.paused);
      expect(dependencies.listeningBloc.state.data.goesOnAfterCall, isTrue);
      expect(find.bySemanticsLabel('Pause'), findsOneWidget);

      await tap(tester, 'Pause');
      expect(find.bySemanticsLabel('Play'), findsOneWidget);
      sound.interrupt(SoundInterruption.over);
      await settle(tester);
      expect(narrator.state.status, NarrationStatus.paused);
      expect(find.bySemanticsLabel('Play'), findsOneWidget);
    });

    testWidgets('left alone, the voice goes on after the call', (tester) async {
      await open(tester);
      await tap(tester, 'Play');
      narrator.sound();
      sound.interrupt(SoundInterruption.began);
      await settle(tester);
      sound.interrupt(SoundInterruption.over);
      await settle(tester);
      expect(narrator.state.status, NarrationStatus.preparing);
      expect(find.bySemanticsLabel('Pause'), findsOneWidget);
    });

    testWidgets('three failures in a row are told, and Play tries again', (tester) async {
      await open(tester);
      await read(tester, 5);
      narrator.show(5, NarrationStatus.failed);
      await settle(tester);
      expect(find.textContaining('could not be read aloud'), findsOneWidget);
      await tap(tester, 'Play');
      expect(narrator.state.status, NarrationStatus.preparing);
      expect(find.textContaining('could not be read aloud'), findsNothing);
    });
  });

  group('the tools', () {
    testWidgets('the speed goes round', (tester) async {
      await open(tester);
      for (final speed in ['1.25×', '1.5×', '2×', '0.75×', '1×']) {
        await tester.tap(find.text('Speed'));
        await settle(tester);
        expect(find.text(speed), findsOneWidget);
      }
      await tester.tap(find.text('Speed'));
      await settle(tester);
      expect(narrator.speed, 1.25);
      expect(dependencies.settingsBloc.state.data.speed, 1.25);
    });

    testWidgets('the timer is set in its sheet, shown, and switched off', (tester) async {
      await open(tester);
      await tester.tap(find.text('Timer'));
      await settle(tester);
      expect(find.text('Stop reading after'), findsOneWidget);
      expect(find.text('Off'), findsNothing);
      for (final option in ['30 minutes', '1 hour', 'This chapter']) {
        expect(find.text(option), findsOneWidget);
      }
      await tester.tap(find.text('15 minutes'));
      await settle(tester);
      expect(find.text('Stop reading after'), findsNothing);
      expect(
        dependencies.listeningBloc.state.data.sleepTimer,
        const SleepAfter(Duration(minutes: 15)),
      );

      await tester.tap(find.text('15 min'));
      await settle(tester);
      await tester.tap(find.text('Off'));
      await settle(tester);
      expect(dependencies.listeningBloc.state.data.sleepTimer, isNull);
      expect(find.text('Timer'), findsOneWidget);
    });

    testWidgets('the voice of the book is changed in its sheet', (tester) async {
      await open(tester);
      await tester.tap(find.text('Nora'));
      await settle(tester);
      expect(find.byTooltip('Hear June'), findsOneWidget);
      await tester.tap(find.text('June'));
      await settle(tester);
      expect(find.byTooltip('Hear June'), findsNothing);
      expect(find.text('June'), findsOneWidget);
      expect(listening.saved, contains('1: voice 3'));
    });

    testWidgets('"Aa" sets the theme and the size of the text', (tester) async {
      double size() => tester.widget<BookTextView>(find.byType(BookTextView)).textSize;
      await open(tester);
      expect(size(), 19);
      await tester.tap(find.bySemanticsLabel('Text size and theme'));
      await settle(tester);
      await tester.tap(find.bySemanticsLabel('Size 5 of 5'));
      await settle(tester);
      expect(size(), 28);
      await tester.tap(find.text('Night'));
      await settle(tester);
      expect(dependencies.settingsBloc.state.data.theme, ThemeChoice.dark);
      expect(Theme.of(tester.element(find.byType(BookTextView))).brightness, Brightness.dark);
      // The open sheet turns with the page.
      final sheet = find.descendant(of: find.byType(BottomSheet), matching: find.byType(Material));
      expect(tester.widget<Material>(sheet.first).color, AppColors.dark.surface);
    });
  });

  testWidgets('the time is of the chapter, at the speed', (tester) async {
    // At 13 letters a second and speed 1: 4 minutes and a bit behind, almost 51 minutes to go.
    const minute = 13 * 60;
    ListeningBook book() => bookOf([
      for (final letters in [minute * 4 + 100, minute * 51 - 300]) ['a' * letters],
    ], place: 1);
    listening.books[1] = book();
    await open(tester);
    expect(find.text('4 min'), findsOneWidget);
    expect(find.text('51 min left'), findsOneWidget);
    for (var i = 0; i < 3; i++) {
      await tester.tap(find.text('Speed'));
      await settle(tester);
    }
    expect(find.text('2 min'), findsOneWidget);
    expect(find.text('26 min left'), findsOneWidget);
  });

  group('without the voices', () {
    for (final window in const [_phone, Size(466, 678), Size(844, 390)]) {
      testWidgets('the download stands in place of the buttons in $window', (tester) async {
        voices.directory = null;
        await open(tester, window: window);
        expect(bookTextRect(tester, 'Sentence 5.'), isNotNull);
        expect(find.bySemanticsLabel('Play'), findsNothing);
        expect(find.text('Speed'), findsNothing);

        final download = find.text('Download voices, 145\u00a0MB');
        await tester.ensureVisible(download);
        await tester.tap(download);
        await settle(tester);
        expect(find.byType(VoiceDownloadScreen), findsOneWidget);
        await tester.binding.handlePopRoute();
        await settle(tester);
        expect(find.textContaining('Downloading:'), findsOneWidget);
        expect(find.text('Show download'), findsOneWidget);

        voices.finish();
        await settleDownload(tester);
        expect(find.bySemanticsLabel('Play'), findsOneWidget);
      });
    }
  });

  for (final status in [NarrationStatus.playing, NarrationStatus.paused]) {
    testWidgets('the voice stays in view when the window turns as it goes on, ${status.name}', (
      tester,
    ) async {
      listening.books[1] = listeningBook(1, chapters: 60, place: 100);
      await open(tester);
      for (final (turn, window) in const [
        Size(844, 390),
        _phone,
        Size(466, 678),
        Size(951, 669),
        _phone,
        Size(640, 360),
      ].indexed) {
        for (var step = 1; step <= 6; step++) {
          setWindow(tester, turn.isEven ? _phone : const Size(844, 390));
          narrator.show(100, status);
          await settle(tester);

          narrator.show(100 + step, status);
          // The bloc has heard of it, and no frame has been drawn yet.
          await tester.idle();
          setWindow(tester, window);
          await settle(tester);
          final view = tester.getRect(find.byType(BookTextView));
          final rect = bookTextRect(tester, 'Sentence ${100 + step}.');
          expect(rect, isNotNull, reason: '$step on, in $window');
          expect(
            rect!.top,
            inInclusiveRange(view.top, view.top + view.height / 3),
            reason: '$step on, in $window',
          );
          expect(find.text('Back to the voice'), findsNothing);
        }
      }
    }, variant: const TargetPlatformVariant({TargetPlatform.android, TargetPlatform.iOS}));
  }

  group('while the text is moving under the listener, the place is kept', () {
    Future<void> fling(WidgetTester tester) async {
      await tester.fling(find.byType(BookTextView), const Offset(0, -300), 2500);
      await tester.pump();
      for (var i = 0; i < 10; i++) {
        await tester.pump(const Duration(milliseconds: 20));
      }
    }

    Future<void> hold(WidgetTester tester) async {
      final finger = await tester.startGesture(tester.getCenter(find.byType(BookTextView)));
      addTearDown(finger.removePointer);
      for (var i = 0; i < 12; i++) {
        await finger.moveBy(const Offset(0, -20));
        await tester.pump(const Duration(milliseconds: 16));
      }
    }

    (int, double) atTop(WidgetTester tester) {
      final edge = tester.getRect(find.byType(BookTextView)).top + 18;
      for (var s = 0; s < 240; s++) {
        final top = bookTextRect(tester, 'Sentence $s.')?.top;
        if (top != null && top >= edge) return (s, top);
      }
      fail('Nothing is in sight');
    }

    const platforms = TargetPlatformVariant(<TargetPlatform>{
      TargetPlatform.android,
      TargetPlatform.iOS,
    });

    for (final (how, move) in [('a fling', fling), ('a held finger', hold)]) {
      testWidgets('when the failure message appears during $how', (tester) async {
        listening.books[1] = listeningBook(1, chapters: 60, place: 100);
        await open(tester);
        await read(tester, 100);
        await move(tester);
        final (seen, top) = atTop(tester);
        expect(seen, greaterThan(100));
        narrator.show(100, NarrationStatus.failed);
        await settle(tester);
        expect(find.textContaining('could not be read aloud'), findsOneWidget);
        expect(atTop(tester).$1, seen);
        expect(atTop(tester).$2, moreOrLessEquals(top, epsilon: 40));
      }, variant: platforms);

      testWidgets('when the download gives way to the buttons during $how', (tester) async {
        voices.directory = null;
        listening.books[1] = listeningBook(1, chapters: 60, place: 100);
        await open(tester);
        await tester.tap(find.text('Download voices, 145\u00a0MB'));
        await settle(tester);
        await tester.binding.handlePopRoute();
        await settle(tester);
        await move(tester);
        final (seen, top) = atTop(tester);
        expect(seen, greaterThan(100));
        voices.finish();
        await settleDownload(tester);
        expect(find.bySemanticsLabel('Play'), findsOneWidget);
        expect(atTop(tester).$1, seen);
        expect(atTop(tester).$2, moreOrLessEquals(top, epsilon: 40));
      }, variant: platforms);
    }
  });

  testWidgets('another shape of the window keeps the place looked at and an open sheet', (
    tester,
  ) async {
    await open(tester);
    await tester.drag(find.byType(BookTextView), const Offset(0, -300));
    await settle(tester);
    expect(find.text('Back to the voice'), findsOneWidget);
    await tester.tap(find.text('Timer'));
    await settle(tester);
    setWindow(tester, const Size(844, 390));
    await settle(tester);
    expect(tester.takeException(), isNull);
    expect(find.text('Stop reading after'), findsOneWidget);
    expect(find.text('Back to the voice'), findsOneWidget);
  });
}
