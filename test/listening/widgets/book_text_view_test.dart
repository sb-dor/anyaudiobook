import 'package:anyaudiobook/_core/localization/localization.dart';
import 'package:anyaudiobook/listening/models/listening_book.dart';
import 'package:anyaudiobook/listening/widgets/book_text_row.dart';
import 'package:anyaudiobook/listening/widgets/book_text_view.dart';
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
  final tapped = <int>[];

  setUp(() {
    sentence = ValueNotifier<int>(0);
    size = ValueNotifier<double>(19);
    tapped.clear();
  });

  tearDown(() {
    sentence.dispose();
    size.dispose();
  });

  Future<void> pump(
    WidgetTester tester,
    ListeningBook book, {
    Set<int> noted = const <int>{},
    Size window = const Size(390, 600),
    ThemeData? theme,
  }) async {
    setWindow(tester, window);
    await tester.pumpWidget(
      MaterialApp(
        theme: theme ?? AppThemeData.light(),
        localizationsDelegates: const <LocalizationsDelegate<Object?>>[Localization.delegate],
        supportedLocales: Localization.supportedLocales,
        home: Scaffold(
          body: ListenableBuilder(
            listenable: Listenable.merge([sentence, size]),
            builder: (context, _) => BookTextView(
              book: book,
              sentence: sentence.value,
              noted: noted,
              textSize: size.value,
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
