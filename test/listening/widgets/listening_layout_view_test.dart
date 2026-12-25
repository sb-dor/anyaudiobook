import 'dart:math' as math;
import 'dart:ui' show DisplayFeature, DisplayFeatureState, DisplayFeatureType;

import 'package:anyaudiobook/_core/navigation/app_navigator.dart';
import 'package:anyaudiobook/_core/navigation/app_pages.dart';
import 'package:anyaudiobook/library/widgets/library_screen.dart';
import 'package:anyaudiobook/listening/bloc/listening_bloc.dart';
import 'package:anyaudiobook/listening/models/listening_book.dart';
import 'package:anyaudiobook/listening/widgets/book_text_view.dart';
import 'package:anyaudiobook/listening/widgets/chapter_time_bar.dart';
import 'package:anyaudiobook/listening/widgets/chapters_pane.dart';
import 'package:anyaudiobook/listening/widgets/notes_pane.dart';
import 'package:anyaudiobook/listening/widgets/play_button.dart';
import 'package:anyaudiobook/narration/data/book_narrator.dart';
import 'package:flutter/rendering.dart' show RenderParagraph;
import 'package:flutter_bloc/flutter_bloc.dart' show Bloc, BlocObserver;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ui/ui.dart' show AppColors, SegmentedSwitch;

import '../../helpers/book_text.dart';
import '../../helpers/fake_library.dart';
import '../../helpers/fake_listening.dart';
import '../../helpers/fake_voice_download.dart';
import '../../helpers/fonts.dart';
import '../../helpers/in_view.dart';
import '../../helpers/pump_app.dart';
import '../../helpers/sizes.dart';

/// Tells what is sent to the bloc of the player.
class _Events extends BlocObserver {
  final List<Object?> sent = <Object?>[];

  @override
  void onEvent(Bloc<Object?, Object?> bloc, Object? event) {
    super.onEvent(bloc, event);
    if (bloc is ListeningBloc) sent.add(event);
  }
}

DisplayFeature _fold(Rect bounds, {bool hinge = false}) => DisplayFeature(
  bounds: bounds,
  type: hinge ? DisplayFeatureType.hinge : DisplayFeatureType.fold,
  state: hinge ? DisplayFeatureState.postureFlat : DisplayFeatureState.postureHalfOpened,
);

/// Foldables at a larger display size: half of them is too narrow for a strip beside the pane.
const List<Size> _small = <Size>[
  Size(656, 679),
  Size(647, 539),
  Size(568, 589),
  Size(561, 467),
  Size(518, 647),
];

/// The windows with a fold: what they are, the size and the fold.
final List<(String, Size, DisplayFeature)> _folded = [
  ('across a flip phone', const Size(411, 960), _fold(const Rect.fromLTWH(0, 480, 411, 0))),
  ('across, above the middle', const Size(411, 960), _fold(const Rect.fromLTWH(0, 400, 411, 0))),
  ('across, below the middle', const Size(411, 960), _fold(const Rect.fromLTWH(0, 600, 411, 0))),
  ('across a tablet', const Size(669, 951), _fold(const Rect.fromLTWH(0, 475, 669, 0))),
  ('across a low window', const Size(844, 390), _fold(const Rect.fromLTWH(0, 195, 844, 0))),
  ('across, a hinge', const Size(720, 1114), _fold(const Rect.fromLTWH(0, 540, 720, 34))),
  ('down a foldable', const Size(832, 750), _fold(const Rect.fromLTWH(416, 0, 0, 750))),
  ('down, left of the middle', const Size(832, 750), _fold(const Rect.fromLTWH(340, 0, 0, 750))),
  ('down, right of the middle', const Size(832, 750), _fold(const Rect.fromLTWH(490, 0, 0, 750))),
  ('down a tall window', const Size(700, 840), _fold(const Rect.fromLTWH(350, 0, 0, 840))),
  ('down with the strip', const Size(951, 669), _fold(const Rect.fromLTWH(475, 0, 0, 669))),
  ('down a low window', const Size(844, 390), _fold(const Rect.fromLTWH(422, 0, 0, 390))),
  for (final size in _small)
    ('down the middle', size, _fold(Rect.fromLTWH(size.width / 2, 0, 0, size.height))),
  (
    'down, a hinge',
    const Size(1114, 720),
    _fold(const Rect.fromLTWH(540, 0, 34, 720), hinge: true),
  ),
];

void main() {
  setUpAll(loadAppFonts);

  late FakeNarrator narrator;
  late FakeListeningRepository listening;
  late FakeVoiceDownloadRepository voices;

  setUp(() {
    narrator = FakeNarrator();
    listening = FakeListeningRepository([listeningBook(1, chapters: 60, place: 101)]);
    voices = FakeVoiceDownloadRepository(directory: '/voices');
  });

  Future<void> open(WidgetTester tester, Size window, {DisplayFeature? fold}) async {
    setWindow(tester, window);
    if (fold != null) tester.view.displayFeatures = [fold];
    await pumpApp(
      tester,
      library: FakeLibraryRepository([libraryBook(1)]),
      voices: voices,
      narrator: narrator,
      listening: listening,
    );
    AppNavigator.rootOf(tester.element(find.byType(LibraryScreen, skipOffstage: false)))!
        .show(ListeningPage(1));
    await settle(tester);
  }

  final text = find.byType(BookTextView);
  final chapters = find.byType(ChaptersPane);
  final notes = find.byType(NotesPane);
  final play = find.byType(PlayButton);
  final paneSwitch = find.byWidgetPredicate((widget) => widget is SegmentedSwitch);

  /// Expects [sentence] in the upper third of the text.
  void expectAtVoice(WidgetTester tester, int sentence, {String? reason}) {
    final view = tester.getRect(text);
    final rect = bookTextRect(tester, 'Sentence $sentence.');
    expect(rect, isNotNull, reason: reason);
    expect(rect!.top, inInclusiveRange(view.top, view.top + view.height / 3), reason: reason);
    expect(find.text('Back to the voice'), findsNothing, reason: reason);
  }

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
        await open(tester, size);
        expect(chapters, findsNothing);
        expect(notes, findsNothing);
        expect(paneSwitch, findsNothing);
        expect(find.byTooltip('Back'), findsOneWidget);
        final button = tester.getCenter(play);
        if (size.height < 700 && size.width >= 440) {
          expect(button.dx, greaterThan(tester.getRect(text).right));
        } else {
          expect(button.dy, greaterThan(tester.getRect(text).bottom));
          expect(button.dx, closeTo(size.width / 2, 1));
        }
      });
    }

    testWidgets('(951, 669): the text, the pane, and the buttons at the right edge', (
      tester,
    ) async {
      await open(tester, const Size(951, 669));
      expect(tester.getRect(text).right, lessThanOrEqualTo(476));
      expect(tester.getRect(notes).left, greaterThanOrEqualTo(475));
      expect(tester.getRect(notes).right, lessThanOrEqualTo(859));
      expect(tester.getRect(play).left, greaterThan(859));
      // The time and the tools are under the pane.
      expect(tester.getRect(find.text('Speed')).top, greaterThan(tester.getRect(notes).bottom - 1));
      expect(tester.getCenter(find.text('Speed')).dx, inInclusiveRange(475, 859));
      expect(find.byTooltip('Back'), findsOneWidget);
    });

    testWidgets('(832, 750): the text, and the pane with the buttons under it', (tester) async {
      await open(tester, const Size(832, 750));
      expect(tester.getRect(text).right, lessThanOrEqualTo(416));
      expect(tester.getRect(notes).left, greaterThanOrEqualTo(416));
      expect(tester.getCenter(play).dx, closeTo(416 + 208, 1));
      expect(tester.getRect(play).top, greaterThan(tester.getRect(notes).bottom));
      // The text goes down to the edge.
      expect(tester.getRect(text).bottom, 750);
    });

    for (final (size, left, right) in const [
      (Size(1180, 820), 272.0, 300.0),
      (Size(1440, 900), 288.0, 340.0),
    ]) {
      testWidgets('$size: the chapters, the text with the buttons, the notes', (tester) async {
        await open(tester, size);
        expect(paneSwitch, findsNothing);
        expect(tester.getRect(chapters).right, closeTo(left, 1));
        expect(tester.getRect(text).left, closeTo(left, 1));
        expect(tester.getRect(text).right, closeTo(size.width - right, 1));
        expect(tester.getRect(notes).left, closeTo(size.width - right, 1));
        expect(tester.getRect(play).top, greaterThan(tester.getRect(text).bottom));
        expect(
          tester.getCenter(play).dx,
          closeTo((left + size.width - right) / 2, 1),
          reason: 'the buttons are under the text',
        );
        expect(find.text('Chapters'), findsOneWidget);
        expect(find.text('Notes in this chapter'), findsOneWidget);
        expect(find.text('No notes in this chapter yet'), findsOneWidget);
        // The way back is over the chapters, and only there.
        expect(tester.getCenter(find.byTooltip('Back')).dx, lessThan(left));
      });
    }

    testWidgets('lines of the text are not longer than 600 in the widest window', (tester) async {
      listening.books[1] = bookOf([
        [List.filled(200, 'word').join(' ')],
      ]);
      await open(tester, const Size(2400, 1200));
      expect(bookTextRect(tester, List.filled(200, 'word').join(' '))!.width, lessThan(601));
    });

    testWidgets('the insets are kept by the pane that touches the edge, once', (tester) async {
      setWindow(tester, const Size(951, 669));
      tester.view.padding = const FakeViewPadding(top: 20, bottom: 21, right: 84);
      await open(tester, const Size(951, 669));
      final strip = tester.getRect(play);
      expect(strip.right, lessThanOrEqualTo(951));
      expect(tester.getRect(notes).right, closeTo(951 - 92, 1));
      expect(tester.getRect(text).right, closeTo(475.5, 1));

      setWindow(tester, const Size(1180, 820));
      tester.view.padding = const FakeViewPadding(top: 24, bottom: 20, left: 40, right: 40);
      await settle(tester);
      expect(tester.getRect(text).left, closeTo(272 + 40, 1));
      expect(tester.getRect(text).right, closeTo(1180 - 300 - 40, 1));
      expect(tester.takeException(), isNull);
    });
  });

  testWidgets('a strip within a wide inset takes nothing more from the pane', (tester) async {
    tester.view.padding = const FakeViewPadding(right: 84, bottom: 21);
    await open(tester, const Size(951, 669));
    expect(tester.getRect(notes).right, closeTo(951 - 92, 1));
    expect(tester.getRect(paneSwitch).left, closeTo(475.5 + 24, 1));
  });

  group('with a fold', () {
    for (final (what, size, fold) in _folded) {
      testWidgets('$what, the parts keep to their sides', (tester) async {
        await open(tester, size, fold: fold);
        final bounds = fold.bounds;
        if (bounds.width > bounds.height) {
          expect(tester.getRect(text).bottom, lessThanOrEqualTo(bounds.top));
          expect(tester.getRect(play).top, greaterThanOrEqualTo(bounds.bottom));
          expect(find.text('Speed'), findsOneWidget);
          expect(notes, findsNothing);
        } else {
          expect(tester.getRect(text).right, lessThanOrEqualTo(bounds.left));
          expect(tester.getRect(notes).left, greaterThanOrEqualTo(bounds.right));
          expect(tester.getRect(play).left, greaterThanOrEqualTo(bounds.right));
        }
        expectAtVoice(tester, 101);
      });
    }

    testWidgets('the buttons are large where there is room', (tester) async {
      await open(tester, const Size(411, 960), fold: _folded.first.$3);
      expect(tester.getSize(play), const Size.square(85));
      await tester.pumpWidget(const SizedBox());
      await open(tester, const Size(669, 951), fold: _fold(const Rect.fromLTWH(0, 475, 669, 0)));
      expect(tester.getSize(play), const Size.square(110));
    });

    testWidgets('that opens and closes, the voice stays in sight', (tester) async {
      await open(tester, const Size(832, 750));
      narrator.show(101, NarrationStatus.playing);
      await settle(tester);
      final calls = narrator.calls.length;
      final state = tester.state(text);
      for (final features in [
        [_fold(const Rect.fromLTWH(416, 0, 0, 750))],
        <DisplayFeature>[],
        [_fold(const Rect.fromLTWH(0, 375, 832, 0))],
        <DisplayFeature>[],
      ]) {
        tester.view.displayFeatures = features;
        await settle(tester);
        expect(tester.state(text), same(state));
        expectAtVoice(tester, 101);
      }
      expect(narrator.calls.length, calls);
    });
  });

  /// Expects no text and no button to stand on both sides of [fold], or on it.
  void expectClearOf(WidgetTester tester, Rect fold) {
    Rect seen(Finder finder) {
      var rect = tester.getRect(finder);
      for (final scroll
          in find.ancestor(of: finder, matching: find.byType(Scrollable)).evaluate()) {
        rect = rect.intersect(tester.getRect(find.byWidget(scroll.widget)));
      }
      return rect;
    }

    final things = find.byWidgetPredicate(
      (widget) => widget is RichText || widget is InkResponse || widget is ButtonStyleButton,
    );
    for (final thing in things.evaluate()) {
      final rect = seen(find.byElementPredicate((element) => element == thing));
      if (rect.width <= 0 || rect.height <= 0) continue;
      final clear = fold.width > fold.height
          ? rect.bottom <= fold.top + .01 || rect.top >= fold.bottom - .01
          : rect.right <= fold.left + .01 || rect.left >= fold.right - .01;
      expect(clear, isTrue, reason: '${thing.widget} at $rect crosses $fold');
    }
  }

  group('everything fits', () {
    Future<void> check(WidgetTester tester, Rect? fold, {required bool ru}) async {
      Future<void> look() async {
        expect(tester.takeException(), isNull);
        expectWholeWords(tester);
        if (fold != null) expectClearOf(tester, fold);
        await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
        await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
      }

      await look();
      for (final label
          in ru
              ? ['Предыдущий абзац', 'Слушать', 'Следующий абзац']
              : ['Previous paragraph', 'Play', 'Next paragraph']) {
        expectInView(tester, find.bySemanticsLabel(label));
      }
      if (tester.any(paneSwitch)) {
        await tester.tap(find.text(ru ? 'Главы' : 'Chapters'));
        await settle(tester);
        await look();
      }
      narrator.show(101, NarrationStatus.failed);
      await settle(tester);
      await look();
      for (final sheet in ru ? ['Таймер', 'Нора'] : ['Timer', 'Nora']) {
        await tester.tap(find.text(sheet));
        await settle(tester);
        expect(tester.takeException(), isNull);
        if (fold != null) expectClearOf(tester, fold);
        await tester.tap(find.byTooltip(ru ? 'Закрыть' : 'Close'));
        await settle(tester);
      }
    }

    for (final locale in languages) {
      for (final scale in [1.0, 1.3, 1.5]) {
        for (final (what, size, fold) in <(String, Size, DisplayFeature?)>[
          ('', const Size(951, 669), null),
          ('', const Size(832, 750), null),
          ('', const Size(800, 480), null),
          ('', const Size(669, 951), null),
          ('', const Size(1100, 700), null),
          ('', const Size(1180, 820), null),
          ('', const Size(1440, 900), null),
          ..._folded,
        ]) {
          testWidgets('$size $what in $locale at $scale', (tester) async {
            final semantics = tester.ensureSemantics();
            setLargeText(tester, size, locale, scale: scale);
            await open(tester, size, fold: fold);
            await check(tester, fold?.bounds, ru: locale.languageCode == 'ru');
            semantics.dispose();
          });

          testWidgets('$size $what in $locale at $scale without the voices', (tester) async {
            voices.directory = null;
            setLargeText(tester, size, locale, scale: scale);
            await open(tester, size, fold: fold);
            expect(tester.takeException(), isNull);
            expect(play, findsNothing);
            if (fold != null) expectClearOf(tester, fold.bounds);
            expect(tester.getSize(text).height, greaterThan(60));
          });
        }
      }
    }
  });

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
      for (final scale in [1.0, 1.5]) {
        testWidgets('by its $what at $scale overflows nowhere and keeps the voice in sight', (
          tester,
        ) async {
          setLargeText(tester, sizes.first, const Locale('ru'), scale: scale);
          await open(tester, sizes.first);
          narrator.show(101, NarrationStatus.playing);
          await settle(tester);
          final events = _Events();
          final observer = Bloc.observer;
          Bloc.observer = events;
          addTearDown(() => Bloc.observer = observer);
          final state = tester.state(text);
          for (final size in [...sizes, ...sizes.reversed]) {
            tester.view.physicalSize = size;
            await tester.pump();
            expect(tester.takeException(), isNull, reason: '$size');
            expect(tester.state(text), same(state), reason: '$size');
            await tester.pump();
            final view = tester.getRect(text);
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
    }
  });

  for (final scale in [1.0, 1.5]) {
    testWidgets('a fold anywhere between a third and two thirds, at $scale', (tester) async {
      setLargeText(tester, const Size(832, 750), const Locale('ru'), scale: scale);
      await open(tester, const Size(832, 750));
      for (final size in const [Size(832, 750), Size(951, 669), Size(669, 951), Size(411, 960)]) {
        for (var part = .35; part <= .65; part += .05) {
          for (final bounds in [
            // Down a window as narrow as a phone there is no room for two halves.
            if (size.width > 600) Rect.fromLTWH(size.width * part, 0, 0, size.height),
            Rect.fromLTWH(0, size.height * part, size.width, 0),
          ]) {
            tester.view.physicalSize = size;
            tester.view.displayFeatures = [_fold(bounds)];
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

  for (final locale in languages) {
    for (final scale in [1.0, 1.3, 1.5]) {
      for (final size in const [..._small, Size(844, 390), Size(951, 669), Size(832, 750)]) {
        testWidgets('a fold down $size anywhere leaves every button whole, in $locale at $scale', (
          tester,
        ) async {
          final semantics = tester.ensureSemantics();
          final ru = locale.languageCode == 'ru';
          setLargeText(tester, size, locale, scale: scale);
          await open(tester, size);
          final time = find.byType(ChapterTimeBar);
          for (var percent = 35; percent <= 65; percent += 5) {
            final bounds = Rect.fromLTWH(size.width * percent / 100, 0, 0, size.height);
            tester.view.displayFeatures = [_fold(bounds)];
            await settle(tester);
            for (final pane in ru ? ['Главы', 'Заметки'] : ['Chapters', 'Notes']) {
              await tester.tap(find.descendant(of: paneSwitch, matching: find.text(pane)));
              await settle(tester);
              final reason = '$pane, the fold at $percent %';
              expect(tester.takeException(), isNull, reason: reason);
              // A heading of the book in a column of 150 px goes on in the next line.
              expectWholeWords(tester, except: text);
              expectClearOf(tester, bounds);
              await expectLater(tester, meetsGuideline(androidTapTargetGuideline), reason: reason);
              for (final label
                  in ru
                      ? ['Предыдущий абзац', 'Предыдущее предложение', 'Слушать']
                      : ['Previous paragraph', 'Previous sentence', 'Play']) {
                expectInView(tester, find.bySemanticsLabel(label));
              }
              for (final label
                  in ru
                      ? ['Следующее предложение', 'Следующий абзац', 'Таймер', 'Голос']
                      : ['Next sentence', 'Next paragraph', 'Timer', 'Voice']) {
                expectInView(tester, find.bySemanticsLabel(label));
              }
              expectInView(tester, time);
              for (final segment in tester.widgetList<InkWell>(
                find.descendant(of: paneSwitch, matching: find.byType(InkWell)),
              )) {
                final area = tester.getRect(find.byWidget(segment));
                expect(area.shortestSide, greaterThanOrEqualTo(48), reason: reason);
              }
              if (tester.any(chapters)) {
                expectInView(
                  tester,
                  find.descendant(of: chapters, matching: find.text('Chapter 26')),
                );
              }
              // Something is left for the pane itself.
              expect(
                tester.getSize(tester.any(chapters) ? chapters : notes).height,
                greaterThanOrEqualTo(48),
                reason: reason,
              );
            }
          }
          semantics.dispose();
        });
      }
    }
  }

  group('from one layout to another', () {
    const open951 = Size(951, 669);
    const closed = Size(466, 678);

    testWidgets('while the voice reads, nothing is sent and its sentence stays in view', (
      tester,
    ) async {
      await open(tester, open951);
      narrator.show(101, NarrationStatus.playing);
      await settle(tester);
      final state = tester.state(text);
      final events = _Events();
      final observer = Bloc.observer;
      Bloc.observer = events;
      addTearDown(() => Bloc.observer = observer);
      for (final size in const [closed, open951, Size(1180, 820), Size(820, 1180), open951]) {
        setWindow(tester, size);
        await settle(tester);
        expect(tester.state(text), same(state));
        expectAtVoice(tester, 101, reason: '$size');
      }
      expect(events.sent, isEmpty);
      expect(narrator.state.status, NarrationStatus.playing);
    });

    testWidgets('the place the listener scrolled to stays in view', (tester) async {
      await open(tester, open951);
      await tester.drag(text, const Offset(0, -900));
      await settle(tester);
      int first() {
        final top = tester.getRect(text).top + 18;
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
      await open(tester, open951);
      expect(notes, findsOneWidget);
      await tester.tap(find.text('Chapters'));
      await settle(tester);
      expect(notes, findsNothing);
      for (final size in const [closed, Size(1180, 820), Size(832, 750)]) {
        setWindow(tester, size);
        await settle(tester);
      }
      expect(chapters, findsOneWidget);
      expect(notes, findsNothing);
    });
  });

  group('the chapters', () {
    /// The titles of the rows in sight.
    List<String> rows(WidgetTester tester) => [
      for (final paragraph in tester.renderObjectList<RenderParagraph>(
        find.descendant(of: chapters, matching: find.byType(RichText)),
      ))
        if (paragraph.text.toPlainText() case final title when title.startsWith('Chapter')) title,
    ];

    Color? colorOf(WidgetTester tester, String title) => tester
        .widget<Material>(
          find
              .ancestor(
                of: find.descendant(of: chapters, matching: find.text(title)),
                matching: find.byType(Material),
              )
              .first,
        )
        .color;

    testWidgets('open with the one that is read marked and in sight', (tester) async {
      final semantics = tester.ensureSemantics();
      await open(tester, const Size(1180, 820));
      expect(colorOf(tester, 'Chapter 26'), AppColors.light.spokenBackground);
      expect(colorOf(tester, 'Chapter 25'), Colors.transparent);
      final row = tester.getSemantics(
        find.descendant(of: chapters, matching: find.text('Chapter 26')),
      );
      expect(row.flagsCollection.isButton, isTrue);
      expect(row.label, '26\nChapter 26');
      expectInView(tester, find.descendant(of: chapters, matching: find.text('Chapter 26')));
      semantics.dispose();
    });

    testWidgets('a new chapter is marked and comes into sight', (tester) async {
      await open(tester, const Size(1180, 820));
      narrator.show(200, NarrationStatus.playing);
      await settle(tester);
      expect(colorOf(tester, 'Chapter 51'), AppColors.light.spokenBackground);
      expectInView(tester, find.descendant(of: chapters, matching: find.text('Chapter 51')));
    });

    Finder row(int chapter) =>
        find.descendant(of: chapters, matching: find.text('Chapter $chapter'));

    testWidgets('the one that is read stays in sight when the window gets lower', (tester) async {
      await open(tester, const Size(1180, 1000));
      narrator.show(160, NarrationStatus.playing);
      await settle(tester);
      expectInView(tester, row(41));
      for (var height = 1000.0; height >= 700; height -= 20) {
        tester.view.physicalSize = Size(1180, height);
        // At once: not a frame without it.
        await tester.pump();
        expectInView(tester, row(41));
      }
    });

    testWidgets('the one that is read stays in sight when the rows get higher', (tester) async {
      await open(tester, const Size(1180, 720));
      narrator.show(160, NarrationStatus.playing);
      await settle(tester);
      for (final scale in [1.5, 1.0, 1.3]) {
        tester.platformDispatcher.textScaleFactorTestValue = scale;
        addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
        await tester.pump();
        expectInView(tester, row(41));
      }
    });

    testWidgets('a list that was scrolled away stays there when the window gets lower', (
      tester,
    ) async {
      await open(tester, const Size(1180, 1000));
      await tester.drag(chapters, const Offset(0, 3000));
      await settle(tester);
      expectInView(tester, row(1));
      tester.view.physicalSize = const Size(1180, 720);
      await settle(tester);
      expectInView(tester, row(1));
    });

    testWidgets('a new chapter leaves a list that was scrolled away', (tester) async {
      await open(tester, const Size(1180, 820));
      await tester.drag(chapters, const Offset(0, 3000));
      await settle(tester);
      narrator.show(164, NarrationStatus.playing);
      await settle(tester);
      expectInView(tester, row(1));
    });

    /// The voice reads on into [chapter].
    Future<void> readInto(WidgetTester tester, int chapter) async {
      narrator.show((chapter - 1) * 4, NarrationStatus.playing);
      await settle(tester);
    }

    testWidgets('a new chapter does not move the list under a finger, only once it is lifted', (
      tester,
    ) async {
      await open(tester, const Size(1180, 820));
      final before = tester.getRect(row(26));
      final finger = await tester.startGesture(tester.getCenter(row(26)));
      await tester.pump(const Duration(milliseconds: 50));
      await readInto(tester, 51);
      expect(tester.getRect(row(26)), before);
      await finger.cancel();
      await settle(tester);
      expectInView(tester, row(51));
      // The list goes on following.
      await readInto(tester, 20);
      expectInView(tester, row(20));
    });

    testWidgets('several chapters under one finger, the list goes to the last one', (tester) async {
      await open(tester, const Size(1180, 820));
      final finger = await tester.startGesture(tester.getCenter(row(26)));
      await readInto(tester, 45);
      await readInto(tester, 58);
      await finger.cancel();
      await settle(tester);
      expectInView(tester, row(58));
    });

    for (final (what, offset, speed, follows) in const [
      ('a little, then follows', Offset(0, -60), 600.0, true),
      ('away, and stays there', Offset(0, 700), 3000.0, false),
    ]) {
      testWidgets('at a new chapter a list that glides goes on gliding $what', (tester) async {
        await open(tester, const Size(1180, 820));
        await tester.fling(chapters, offset, speed);
        await tester.pump(const Duration(milliseconds: 20));
        narrator.show(200, NarrationStatus.playing);
        await tester.pump();
        await tester.pump();
        final list = find.descendant(of: chapters, matching: find.byType(Scrollable));
        expect(tester.state<ScrollableState>(list).position.isScrollingNotifier.value, isTrue);
        expect(row(51).hitTestable(), findsNothing);
        await settle(tester);
        await settle(tester);
        expect(row(51).hitTestable(), follows ? findsOneWidget : findsNothing);
      });
    }

    testWidgets('a list dragged away during a new chapter stays where it is', (tester) async {
      await open(tester, const Size(1180, 820));
      final finger = await tester.startGesture(tester.getCenter(chapters));
      await finger.moveBy(const Offset(0, 30));
      await readInto(tester, 51);
      await finger.moveBy(const Offset(0, 3000));
      await finger.up();
      await settle(tester);
      expectInView(tester, row(1));
    });

    testWidgets('the first and the last one leave no gap', (tester) async {
      listening.books[1] = listeningBook(1, chapters: 60, place: 239);
      await open(tester, const Size(1180, 820));
      expect(rows(tester).last, 'Chapter 60');
      expect(rows(tester).length, greaterThan(12));
    });

    testWidgets('a book of thousands builds only what is seen', (tester) async {
      listening.books[1] = listeningBook(1, chapters: 3000, place: 11000);
      await open(tester, const Size(1180, 820));
      expect(rows(tester), contains('Chapter 2751'));
      expect(rows(tester).length, lessThan(40));
    });

    for (final play in [false, true]) {
      testWidgets('a tap opens one, ${play ? 'and the voice goes on' : 'paused'}', (tester) async {
        await open(tester, const Size(1180, 820));
        if (play) {
          narrator.show(101, NarrationStatus.playing);
          await settle(tester);
        }
        await tester.tap(find.descendant(of: chapters, matching: find.text('Chapter 28')));
        await settle(tester);
        expect(narrator.state.sentence, 27 * 4);
        expect(narrator.state.status, play ? NarrationStatus.preparing : NarrationStatus.paused);
        expect(find.text('Chapter 28 of 60'), findsOneWidget);
        expectAtVoice(tester, 27 * 4);
      });
    }

    testWidgets('a tap leads the text there also when the listener has scrolled away', (
      tester,
    ) async {
      await open(tester, const Size(1180, 820));
      for (final (title, sentence) in [('Chapter 28', 108), ('Chapter 28', 108)]) {
        await tester.drag(text, const Offset(0, 900));
        await settle(tester);
        expect(find.text('Back to the voice'), findsOneWidget);
        await tester.tap(find.descendant(of: chapters, matching: find.text(title)));
        await settle(tester);
        expectAtVoice(tester, sentence);
      }
    });

    testWidgets('long titles take two lines', (tester) async {
      const title = 'Of the Shapes of Hearts, and what Mr. Allworthy did in the evening';
      final book = listeningBook(1, chapters: 3);
      listening.books[1] = ListeningBook(
        id: 1,
        title: book.title,
        language: 'en',
        voice: 0,
        usesDefaultVoice: false,
        place: 0,
        chapters: [
          for (final chapter in book.chapters)
            BookChapter(
              title: title,
              titleSpoken: false,
              firstSentence: chapter.firstSentence,
              sentenceCount: 4,
            ),
        ],
        sentences: book.sentences,
      );
      await open(tester, const Size(1180, 820));
      final row = find.descendant(of: chapters, matching: find.text(title)).first;
      expect(tester.getSize(row).height, closeTo(39, 1));
      expect(tester.takeException(), isNull);
    });
  });
}
