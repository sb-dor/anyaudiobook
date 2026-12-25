import 'package:anyaudiobook/_core/localization/localization.dart';
import 'package:anyaudiobook/listening/models/listening_book.dart';
import 'package:anyaudiobook/listening/widgets/book_text_row.dart';
import 'package:anyaudiobook/listening/widgets/book_text_view.dart';
import 'package:cupertino_ui/cupertino_ui.dart' show GlobalCupertinoLocalizations;
import 'package:flutter/semantics.dart' show SemanticsAction, SemanticsNode;
import 'package:flutter_localizations/flutter_localizations.dart' show GlobalWidgetsLocalizations;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ui/ui.dart' show AppColors, AppThemeData;

import '../../helpers/book_text.dart';
import '../../helpers/fake_listening.dart';
import '../../helpers/fonts.dart';
import '../../helpers/pump_app.dart';

final Color _yellow = AppColors.light.spokenBackground;
final Color _blue = AppColors.light.noteBackground;

/// Sixty paragraphs of three sentences: `Sentence 7 is a few words long.`
ListeningBook _long() => bookOf([
  for (var p = 0; p < 60; p++) [for (var s = p * 3; s < p * 3 + 3; s++) _text(s)],
]);

String _text(int sentence) => 'Sentence $sentence is a few words long, as they are.';

void main() {
  setUpAll(loadAppFonts);

  late ValueNotifier<int> sentence;
  late ValueNotifier<double> size;
  late ValueNotifier<EdgeInsets> padding;
  final tapped = <int>[];

  setUp(() {
    sentence = ValueNotifier<int>(0);
    size = ValueNotifier<double>(19);
    padding = ValueNotifier<EdgeInsets>(const EdgeInsets.fromLTRB(24, 20, 24, 40));
    tapped.clear();
  });

  tearDown(() {
    sentence.dispose();
    size.dispose();
    padding.dispose();
  });

  Future<void> pump(
    WidgetTester tester,
    ListeningBook book, {
    Set<int> noted = const <int>{},
    Size window = const Size(390, 600),
    ThemeData? theme,
    Locale locale = const Locale('en'),
  }) async {
    setWindow(tester, window);
    await tester.pumpWidget(
      MaterialApp(
        theme: theme ?? AppThemeData.light(),
        localizationsDelegates: const <LocalizationsDelegate<Object?>>[
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
          Localization.delegate,
        ],
        supportedLocales: Localization.supportedLocales,
        locale: locale,
        home: Scaffold(
          body: ListenableBuilder(
            listenable: Listenable.merge([sentence, size, padding]),
            builder: (context, _) => BookTextView(
              book: book,
              sentence: sentence.value,
              noted: noted,
              textSize: size.value,
              padding: padding.value,
              onSentenceTap: tapped.add,
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  Future<void> read(WidgetTester tester, int next) async {
    sentence.value = next;
    await tester.pumpAndSettle();
  }

  void expectInUpperThird(WidgetTester tester, String words) {
    final view = tester.getRect(find.byType(BookTextView));
    final rect = bookTextRect(tester, words);
    expect(rect, isNotNull, reason: '"$words" is not built');
    expect(rect!.top, inInclusiveRange(view.top, view.top + view.height / 3));
  }

  final back = find.text('Back to the voice');

  group('the marks', () {
    testWidgets('the sentence of the voice is yellow, and only that one', (tester) async {
      await pump(
        tester,
        bookOf([
          ['One.', 'Two.'],
          ['Three.'],
        ]),
      );
      expect(bookTextOn(tester, _yellow), ['One.']);
      await read(tester, 2);
      expect(bookTextOn(tester, _yellow), ['Three.']);
    });

    testWidgets('a spoken title of a chapter is a sentence like the others', (tester) async {
      await pump(
        tester,
        bookOf(
          [
            ['The storm'],
            ['One.'],
          ],
          titleSpoken: true,
          chapter: 'The storm',
        ),
      );
      expect(bookTextOn(tester, _yellow), ['The storm']);
      await tapBookText(tester, 'The storm');
      expect(tapped, [0]);
    });

    testWidgets('a title that is not spoken is shown, and cannot be tapped', (tester) async {
      await pump(
        tester,
        bookOf([
          ['One.'],
        ], chapter: 'garden notes'),
      );
      expect(bookTextRect(tester, 'garden notes'), isNotNull);
      expect(bookTextOn(tester, _yellow), ['One.']);
      await tapBookText(tester, 'garden notes');
      expect(tapped, isEmpty);
    });

    testWidgets('a sentence with a note is blue; yellow wins', (tester) async {
      await pump(
        tester,
        bookOf([
          ['One.', 'Two.', 'Three.'],
        ]),
        noted: {0, 2},
      );
      expect(bookTextOn(tester, _yellow), ['One.']);
      expect(bookTextOn(tester, _blue), ['Three.']);
      await read(tester, 1);
      expect(bookTextOn(tester, _blue), ['One.', 'Three.']);
    });

    testWidgets('at night the ink of the sentence is its own', (tester) async {
      await pump(
        tester,
        bookOf([
          ['One.', 'Two.'],
        ]),
        theme: AppThemeData.dark(),
      );
      expect(bookTextOn(tester, AppColors.dark.spokenBackground), ['One.']);
      final inks = <String, Color?>{};
      tester.widget<RichText>(find.byType(RichText).last).text.visitChildren((span) {
        if (span case TextSpan(:final text?, :final style)) inks[text.trim()] = style?.color;
        return true;
      });
      expect(inks['One.'], AppColors.dark.spokenInk);
      expect(inks['Two.'], isNot(AppColors.dark.spokenInk));
    });
  });

  testWidgets('a tap gives the sentence under the finger', (tester) async {
    await pump(tester, _long());
    await tapBookText(tester, 'Sentence 4 is');
    expect(tapped, [4]);
  });

  group('following', () {
    testWidgets('opens at the sentence, however far it is', (tester) async {
      sentence.value = 100;
      await pump(tester, _long());
      expectInUpperThird(tester, _text(100));
    });

    testWidgets('each next sentence comes into the upper third', (tester) async {
      await pump(tester, _long());
      for (var next = 1; next < 30; next++) {
        await read(tester, next);
        expectInUpperThird(tester, _text(next));
      }
      expect(back, findsNothing);
    });

    testWidgets('a sentence whose row was never built comes there too', (tester) async {
      await pump(tester, _long());
      for (final far in [150, 3, 179, 0, 60]) {
        await read(tester, far);
        expectInUpperThird(tester, _text(far));
      }
    });

    testWidgets('a scroll by hand ends it, "Back to the voice" takes it up again', (tester) async {
      await pump(tester, _long());
      await tester.drag(find.byType(BookTextView), const Offset(0, -900));
      await tester.pumpAndSettle();
      expect(back, findsOneWidget);
      final there = bookTextRect(tester, 'Sentence 24 is');
      await read(tester, 1);
      await read(tester, 2);
      expect(bookTextRect(tester, 'Sentence 24 is'), there);

      await tester.tap(back);
      await tester.pumpAndSettle();
      expect(back, findsNothing);
      expectInUpperThird(tester, _text(2));
      await read(tester, 9);
      expectInUpperThird(tester, _text(9));
    });

    testWidgets('a scroll by hand in the middle of the own one ends it', (tester) async {
      await pump(tester, _long());
      sentence.value = 7;
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 60));
      await tester.drag(find.byType(BookTextView), const Offset(0, -300));
      await tester.pumpAndSettle();
      expect(back, findsOneWidget);
    });

    testWidgets('a tapped sentence is followed again', (tester) async {
      await pump(tester, _long());
      await tester.drag(find.byType(BookTextView), const Offset(0, -900));
      await tester.pumpAndSettle();
      await tapBookText(tester, 'Sentence 27 is');
      await read(tester, tapped.single);
      expect(back, findsNothing);
      expectInUpperThird(tester, _text(27));
    });

    testWidgets('ten quick changes end at the last one', (tester) async {
      await pump(tester, _long());
      for (var next = 1; next <= 10; next++) {
        sentence.value = next;
        await tester.pump(const Duration(milliseconds: 40));
      }
      expect(bookTextOn(tester, _yellow), [_text(10)]);
      await tester.pumpAndSettle();
      expectInUpperThird(tester, _text(10));
      expect(back, findsNothing);
    });
  });

  group('another shape of the window', () {
    testWidgets('keeps the sentence of the voice in place', (tester) async {
      sentence.value = 100;
      await pump(tester, _long());
      for (final window in const [Size(844, 324), Size(300, 500), Size(390, 600)]) {
        setWindow(tester, window);
        await tester.pumpAndSettle();
        expectInUpperThird(tester, _text(100));
      }
      for (final step in <double>[28, 17, 24]) {
        size.value = step;
        await tester.pumpAndSettle();
        expectInUpperThird(tester, _text(100));
      }
      expect(back, findsNothing);
    });

    testWidgets('keeps what is looked at when it is another place', (tester) async {
      sentence.value = 100;
      await pump(tester, _long());
      await tester.drag(find.byType(BookTextView), const Offset(0, -900));
      await tester.pumpAndSettle();
      final view = tester.getRect(find.byType(BookTextView));
      final first = [
        for (var s = 100; s < 180; s++)
          if ((bookTextRect(tester, 'Sentence $s is')?.top ?? -1) > view.top) s,
      ].first;
      size.value = 28;
      await tester.pumpAndSettle();
      expectInUpperThird(tester, 'Sentence $first is');
      expect(back, findsOneWidget);
    });
  });

  /// The first sentence whose first line is in sight, under the edge that fades, and where it stands.
  (int, double) atTop(WidgetTester tester) {
    final view = tester.getRect(find.byType(BookTextView));
    for (var s = 0; s < 180; s++) {
      final top = bookTextRect(tester, 'Sentence $s is')?.top;
      if (top != null && top >= view.top + 18) return (s, top - view.top);
    }
    fail('Nothing is in sight');
  }

  const platforms = TargetPlatformVariant(<TargetPlatform>{
    TargetPlatform.android,
    TargetPlatform.iOS,
  });

  /// Frames for [time]; the first one only starts what moves.
  Future<void> run(WidgetTester tester, int time) async {
    await tester.pump();
    for (var passed = 0; passed < time; passed += 20) {
      await tester.pump(const Duration(milliseconds: 20));
    }
  }

  // How the text is moving under the listener's finger, or after it.
  Future<void> fling(WidgetTester tester, {double by = -300, double speed = 2500}) async {
    await tester.fling(find.byType(BookTextView), Offset(0, by), speed);
    await run(tester, 200);
  }

  Future<void> hold(WidgetTester tester) async {
    final finger = await tester.startGesture(tester.getCenter(find.byType(BookTextView)));
    addTearDown(finger.removePointer);
    for (var i = 0; i < 12; i++) {
      await finger.moveBy(const Offset(0, -20));
      await tester.pump(const Duration(milliseconds: 16));
    }
  }

  group('while the text is moving under the listener', () {
    for (final (how, move) in [('a fling', fling), ('a held finger', hold)]) {
      for (final (what, change) in <(String, void Function(WidgetTester))>[
        ('a rotation', (tester) => setWindow(tester, const Size(844, 324))),
        ('a lower window', (tester) => setWindow(tester, const Size(390, 540))),
        ('a new reading size', (tester) => size.value = 28),
      ]) {
        for (final reads in [false, true]) {
          testWidgets('$what keeps the place after $how${reads ? ' as the voice goes on' : ''}', (
            tester,
          ) async {
            sentence.value = 100;
            await pump(tester, _long());
            await move(tester);
            final (seen, below) = atTop(tester);
            expect(seen, greaterThan(100));
            change(tester);
            if (reads) sentence.value = 101;
            await tester.pump();
            await tester.pump();
            await tester.pumpAndSettle();
            final view = tester.getRect(find.byType(BookTextView));
            final now = bookTextRect(tester, 'Sentence $seen is');
            expect(now, isNotNull, reason: 'Sentence $seen is not built');
            // In place, but for a line or two of a sentence that breaks elsewhere.
            expect(now!.top - view.top, moreOrLessEquals(below, epsilon: 45));
            expect(back, findsOneWidget);
          }, variant: platforms);
        }
      }
    }

    testWidgets('not the place of an earlier scroll', (tester) async {
      await pump(tester, _long());
      await tester.drag(find.byType(BookTextView), const Offset(0, -900));
      await tester.pumpAndSettle();
      final (before, _) = atTop(tester);
      await fling(tester);
      final (seen, _) = atTop(tester);
      expect(seen, greaterThan(before + 3));
      size.value = 24;
      await tester.pumpAndSettle();
      expect(atTop(tester).$1, seen);
    }, variant: platforms);

    for (final reads in [false, true]) {
      for (final towards in [true, false]) {
        testWidgets('"Back to the voice" leads there at every moment of a fling '
            '${towards ? 'towards the voice' : 'away from it'}'
            '${reads ? ' as the voice goes on' : ''}', (tester) async {
          sentence.value = 60;
          await pump(tester, _long());
          for (var wait = 0; wait <= 1600; wait += 40) {
            if (towards) {
              await tester.drag(find.byType(BookTextView), const Offset(0, -700));
              await tester.pumpAndSettle();
            }
            await tester.fling(find.byType(BookTextView), Offset(0, towards ? 200 : -200), 6000);
            await run(tester, wait);
            await tester.tap(back);
            if (reads) sentence.value++;
            await tester.pumpAndSettle();
            expectInUpperThird(tester, _text(sentence.value));
            expect(back, findsNothing, reason: 'after $wait ms');
          }
        }, variant: platforms);
      }
    }

    testWidgets('a sentence that comes on the way back is the one it ends at', (tester) async {
      await pump(tester, _long());
      for (var wait = 0; wait <= 320; wait += 20) {
        sentence.value = 60;
        await tester.pumpAndSettle();
        await tester.drag(find.byType(BookTextView), const Offset(0, -500));
        await tester.pumpAndSettle();
        await tester.tap(back);
        await run(tester, wait);
        sentence.value = 62;
        await tester.pumpAndSettle();
        expectInUpperThird(tester, _text(62));
      }
    }, variant: platforms);

    testWidgets('a finger that takes the text in the frame of a new sentence keeps it', (
      tester,
    ) async {
      await pump(tester, _long());
      final finger = await tester.startGesture(tester.getCenter(find.byType(BookTextView)));
      sentence.value = 150;
      await finger.moveBy(const Offset(0, -40));
      await finger.moveBy(const Offset(0, -40));
      await tester.pump();
      await finger.up();
      await tester.pumpAndSettle();
      expect(atTop(tester).$1, lessThan(20));
      expect(back, findsOneWidget);
    }, variant: platforms);
  });

  group('a new shape and a new sentence in one frame', () {
    final shapes = <(String, void Function(WidgetTester))>[
      ('a turn', (tester) => setWindow(tester, const Size(844, 324))),
      ('a turn back', (tester) => setWindow(tester, const Size(324, 844))),
      ('a new padding', (_) => padding.value = const EdgeInsets.fromLTRB(90, 60, 90, 40)),
      ('a larger text', (_) => size.value = 28),
      ('a smaller text', (_) => size.value = 17),
    ];
    // From the voice at sentence 100.
    const steps = [1, 2, 3, 4, 5, 6, 60, -90];

    for (final (what, change) in shapes) {
      for (final reads in [false, true]) {
        final how = reads ? 'playing' : 'paused';

        testWidgets('$what: the voice stays in view, $how', (tester) async {
          for (final step in steps) {
            sentence.value = 100;
            size.value = 19;
            padding.value = const EdgeInsets.fromLTRB(24, 20, 24, 40);
            await pump(tester, _long());
            change(tester);
            sentence.value += step;
            await tester.pump();
            if (reads) sentence.value++;
            await tester.pumpAndSettle();
            expectInUpperThird(tester, _text(sentence.value));
            expect(back, findsNothing);
          }
        }, variant: platforms);

        testWidgets('$what: the place looked at stays, $how', (tester) async {
          for (final step in steps) {
            await tester.pumpWidget(const SizedBox());
            sentence.value = 100;
            size.value = 19;
            padding.value = const EdgeInsets.fromLTRB(24, 20, 24, 40);
            await pump(tester, _long());
            await tester.drag(find.byType(BookTextView), const Offset(0, -900));
            await tester.pumpAndSettle();
            final (seen, _) = atTop(tester);
            change(tester);
            sentence.value += step;
            await tester.pump();
            if (reads) sentence.value++;
            await tester.pumpAndSettle();
            expectInUpperThird(tester, 'Sentence $seen is');
            expect(back, findsOneWidget);
          }
        }, variant: platforms);
      }
    }

    testWidgets('several shapes within 0.3 s, with the voice still and going on', (tester) async {
      for (final reads in [false, true]) {
        for (final wait in [0, 16, 30, 60, 100]) {
          for (final sizes in const [
            [24.0, 28.0, 21.0],
            [28.0, 17.0, 19.0],
          ]) {
            sentence.value = 100;
            size.value = 19;
            await pump(tester, _long());
            for (final (at, next) in sizes.indexed) {
              size.value = next;
              setWindow(tester, at.isEven ? const Size(844, 324) : const Size(390, 600));
              if (reads) sentence.value += 2;
              await tester.pump(Duration(milliseconds: wait));
            }
            await tester.pumpAndSettle();
            expectInUpperThird(tester, _text(sentence.value));
            expect(back, findsNothing);

            for (final next in sizes) {
              size.value = next;
              if (reads) sentence.value += 2;
              await tester.pump(Duration(milliseconds: wait));
            }
            await tester.pumpAndSettle();
            expectInUpperThird(tester, _text(sentence.value));
          }
        }
      }
    }, variant: platforms);
  });

  group('a finger put down while the text goes to the voice', () {
    ScrollPosition position(WidgetTester tester) =>
        tester.state<ScrollableState>(find.byType(Scrollable)).position;

    /// Puts a finger down [wait] ms into the way to a new sentence.
    Future<TestGesture> touch(WidgetTester tester, int wait) async {
      sentence.value = 100;
      await tester.pumpAndSettle();
      sentence.value = 106;
      await tester.pump();
      await run(tester, wait);
      expect(position(tester).isScrollingNotifier.value, isTrue);
      final finger = await tester.startGesture(tester.getCenter(find.byType(BookTextView)));
      final there = position(tester).pixels;
      await tester.pump(const Duration(milliseconds: 100));
      expect(position(tester).pixels, there);
      return finger;
    }

    testWidgets('and lifted lets it arrive', (tester) async {
      await pump(tester, _long());
      for (var wait = 0; wait <= 260; wait += 20) {
        final finger = await touch(tester, wait);
        await finger.up();
        await tester.pumpAndSettle();
        expectInUpperThird(tester, _text(106));
        expect(back, findsNothing);
      }
      // No sentence was tapped.
      expect(tapped, isEmpty);
    }, variant: platforms);

    testWidgets('and taken away by the system lets it arrive', (tester) async {
      await pump(tester, _long());
      final finger = await touch(tester, 60);
      await finger.cancel();
      await tester.pumpAndSettle();
      expectInUpperThird(tester, _text(106));
      expect(back, findsNothing);
    }, variant: platforms);

    testWidgets('and slipped a little either lets it arrive or shows the way back', (tester) async {
      await pump(tester, _long());
      for (final slip in [1.0, 3.0, 6.0, 19.0]) {
        for (var wait = 0; wait <= 260; wait += 20) {
          final finger = await touch(tester, wait);
          await finger.moveBy(Offset(0, -slip));
          await tester.pump(const Duration(milliseconds: 100));
          await finger.up();
          await tester.pumpAndSettle();
          if (tester.any(back)) {
            await tester.tap(back);
            await tester.pumpAndSettle();
          }
          expectInUpperThird(tester, _text(106));
        }
      }
    }, variant: platforms);

    testWidgets('and moved takes the text', (tester) async {
      for (var wait = 0; wait <= 260; wait += 20) {
        await tester.pumpWidget(const SizedBox());
        sentence.value = 100;
        await pump(tester, _long());
        final finger = await touch(tester, wait);
        await finger.moveBy(const Offset(0, -30));
        await finger.moveBy(const Offset(0, -30));
        await tester.pump(const Duration(milliseconds: 100));
        final there = position(tester).pixels;
        await finger.up();
        await tester.pumpAndSettle();
        expect(position(tester).pixels, there);
        expect(back, findsOneWidget);
        await read(tester, 107);
        expect(position(tester).pixels, there);
      }
    }, variant: platforms);

    testWidgets('and lifted after a new sentence lets that one arrive', (tester) async {
      await pump(tester, _long());
      final finger = await touch(tester, 60);
      sentence.value = 108;
      await tester.pump();
      await run(tester, 60);
      await finger.up();
      await tester.pumpAndSettle();
      expectInUpperThird(tester, _text(108));
      expect(back, findsNothing);
    }, variant: platforms);
  });

  testWidgets('a finger put down and lifted on text at rest moves nothing', (tester) async {
    sentence.value = 100;
    await pump(tester, _long());
    final there = bookTextRect(tester, _text(100));
    final finger = await tester.startGesture(tester.getCenter(find.byType(BookTextView)));
    await tester.pump(const Duration(milliseconds: 600));
    await finger.cancel();
    await tester.pumpAndSettle();
    expect(bookTextRect(tester, _text(100)), there);
    expect(back, findsNothing);
  }, variant: platforms);

  testWidgets('a tapped sentence stays where it is until the voice comes there', (tester) async {
    sentence.value = 10;
    await pump(tester, _long());
    for (var step = 0; step < 3; step++) {
      await tester.drag(find.byType(BookTextView), const Offset(0, -500));
      await tester.pumpAndSettle();
    }
    // The first one of a paragraph, which begins at the left edge.
    final there = _text(
      Iterable<int>.generate(
        60,
        (p) => p * 3,
      ).firstWhere((s) => (bookTextRect(tester, _text(s))?.top ?? 0) > 200),
    );
    final at = bookTextRect(tester, there)!.top;
    await tapBookText(tester, there);
    // The one who decides is busy, and answers late.
    for (var frame = 0; frame < 12; frame++) {
      await tester.pump(const Duration(milliseconds: 16));
      expect(bookTextRect(tester, there)?.top, at, reason: 'frame $frame');
    }
    await read(tester, tapped.single);
    expect(there, _text(tapped.single));
    expectInUpperThird(tester, there);
    expect(back, findsNothing);
  }, variant: platforms);

  testWidgets('a finger that takes the text in the middle of a far jump keeps it', (tester) async {
    await pump(tester, _long());
    sentence.value = 150;
    // Laid out around the sentence now, and to be put in place exactly in the next frame.
    await tester.pump();
    final finger = await tester.startGesture(tester.getCenter(find.byType(BookTextView)));
    await finger.moveBy(const Offset(0, -40));
    await finger.moveBy(const Offset(0, -40));
    await tester.pump();
    await tester.pump();
    await finger.up();
    await tester.pumpAndSettle();
    expect(back, findsOneWidget);
    expect(bookTextRect(tester, 'Sentence 150 is')!.top, lessThan(600 * .2 - 20));
  }, variant: platforms);

  testWidgets('a sentence higher than the view keeps what is read of it', (tester) async {
    final words = [for (var i = 0; i < 400; i++) 'word$i'];
    await pump(
      tester,
      bookOf([
        ['One.', words.join(' ')],
        ['Three.'],
      ]),
    );
    await tester.drag(find.byType(BookTextView), const Offset(0, -1500));
    await tester.pumpAndSettle();
    String seen() {
      final view = tester.getRect(find.byType(BookTextView));
      return words.firstWhere(
        (word) => (bookTextRect(tester, '$word ')?.top ?? -1) >= view.top + 18,
      );
    }

    int at() => int.parse(seen().substring(4));
    final before = at();
    expect(before, greaterThan(50));
    setWindow(tester, const Size(844, 324));
    await tester.pumpAndSettle();
    expect(at(), closeTo(before, 25));
  });

  group('a screen reader', () {
    Future<void> goTo(WidgetTester tester, int sentence) async {
      tester.semantics.performAction(
        find.semantics.byLabel(RegExp('^Sentence $sentence is')),
        SemanticsAction.showOnScreen,
        checkForAction: false,
      );
      await tester.pumpAndSettle();
    }

    testWidgets('that brings a sentence into view ends the following', (tester) async {
      final semantics = tester.ensureSemantics();
      await pump(tester, _long());
      final view = tester.getRect(find.byType(BookTextView));
      // Built already, but under the edge.
      const next = 14;
      expect(bookTextRect(tester, 'Sentence $next is'), isNull);
      await goTo(tester, next);
      expect(back, findsOneWidget);
      final there = bookTextRect(tester, 'Sentence $next is')!;
      expect(there.bottom, lessThanOrEqualTo(view.bottom));
      final (shown, _) = atTop(tester);
      await read(tester, 1);
      expect(bookTextRect(tester, 'Sentence $next is'), there);
      size.value = 24;
      await tester.pumpAndSettle();
      expect(atTop(tester).$1, shown);
      semantics.dispose();
    });

    testWidgets('that goes to one in sight changes nothing', (tester) async {
      final semantics = tester.ensureSemantics();
      await pump(tester, _long());
      await goTo(tester, 4);
      expect(back, findsNothing);
      semantics.dispose();
    });

    testWidgets('that scrolls to an offset, as VoiceOver does, ends the following', (tester) async {
      final semantics = tester.ensureSemantics();
      await pump(tester, _long());
      tester.state<ScrollableState>(find.byType(Scrollable)).position.jumpTo(400);
      await tester.pumpAndSettle();
      expect(back, findsOneWidget);
      semantics.dispose();
    });
  });

  group('a paragraph of 3,000 sentences', () {
    final book = bookOf([
      [for (var s = 0; s < 3000; s++) 'and so on for part $s'],
    ]);

    testWidgets('builds only what is seen, also in its middle', (tester) async {
      await pump(tester, book);
      expect(tester.widgetList(find.byType(BookTextRow)).length, lessThan(6));
      await tester.drag(find.byType(BookTextView), const Offset(0, -5000));
      await tester.pumpAndSettle();
      expect(tester.widgetList(find.byType(BookTextRow)).length, lessThan(6));
      await tester.tap(back);
      await read(tester, 1500);
      expectInUpperThird(tester, 'part 1500');
      expect(tester.widgetList(find.byType(BookTextRow)).length, lessThan(6));
    });

    testWidgets('a new sentence builds its row alone', (tester) async {
      sentence.value = 1481;
      await pump(tester, book);
      final built = <Element>{};
      debugOnRebuildDirtyWidget = (element, _) {
        if (element.widget is BookTextRow) built.add(element);
      };
      addTearDown(() => debugOnRebuildDirtyWidget = null);
      await tester.pump();
      sentence.value = 1482;
      await tester.pump();
      debugOnRebuildDirtyWidget = null;
      expect(built, hasLength(1));
    });
  });

  testWidgets('the direction of the text is the one of the language of the book', (tester) async {
    TextDirection direction() => tester
        .widget<RichText>(
          find.descendant(of: find.byType(BookTextRow), matching: find.byType(RichText)).last,
        )
        .textDirection!;
    await pump(
      tester,
      bookOf([
        ['مرحبا بالعالم.', 'جملة ثانية.'],
      ], language: 'ar'),
    );
    expect(direction(), TextDirection.rtl);
    await pump(
      tester,
      bookOf([
        ['مرحبا بالعالم.', 'جملة ثانية.'],
      ], language: 'na'),
    );
    expect(direction(), TextDirection.rtl);
    await pump(
      tester,
      bookOf([
        ['One.', 'Two.'],
      ], language: 'na'),
    );
    expect(direction(), TextDirection.ltr);
  });

  for (final (locale, now) in const [
    (Locale('en'), 'current sentence'),
    (Locale('ru'), 'текущее предложение'),
  ]) {
    testWidgets('a screen reader finds the sentence of the voice in $locale, without being told '
        'of a new one', (tester) async {
      final semantics = tester.ensureSemantics();
      final book = bookOf([
        ['One.', 'Two.'],
        ['Three.'],
      ]);
      await pump(tester, book, locale: locale);
      SemanticsNode node(String sentence) =>
          find.semantics.byLabel(RegExp('^$sentence')).evaluate().single;
      List<String> labels() => [
        for (final sentence in ['One.', 'Two.', 'Three.']) node(sentence).label.trim(),
      ];
      expect(labels(), ['One. ($now)', 'Two.', 'Three.']);
      final nodes = [node('One.').id, node('Two.').id];
      await read(tester, 1);
      expect(labels(), ['One.', 'Two. ($now)', 'Three.']);
      await read(tester, 2);
      expect(labels(), ['One.', 'Two.', 'Three. ($now)']);
      // The focus of the screen reader stays where it is, and nothing is said.
      expect([node('One.').id, node('Two.').id], nodes);
      expect(node('Three.').flagsCollection.isLiveRegion, isFalse);
      expect(tester.takeAnnouncements(), isEmpty);
      semantics.dispose();
    });
  }

  testWidgets('a screen reader reads sentence by sentence and can start at one', (tester) async {
    final semantics = tester.ensureSemantics();
    await pump(
      tester,
      bookOf([
        ['The storm'],
        ['One.', 'Two.'],
      ], titleSpoken: true),
    );
    expect(find.semantics.byLabel(RegExp('^The storm')), findsOne);
    expect(find.semantics.byLabel(RegExp('^One')), findsOne);
    final two = find.semantics.byLabel(RegExp('^Two'));
    tester.semantics.tap(two);
    expect(tapped, [2]);
    semantics.dispose();
  });
}
