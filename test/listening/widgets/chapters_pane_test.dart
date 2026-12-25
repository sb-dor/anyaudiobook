import 'package:anyaudiobook/listening/models/listening_book.dart';
import 'package:anyaudiobook/narration/data/book_narrator.dart';
import 'package:flutter/rendering.dart' show RenderParagraph;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ui/ui.dart' show AppColors;

import '../../helpers/fake_listening.dart';
import '../../helpers/fonts.dart';
import '../../helpers/in_view.dart';
import '../../helpers/player.dart';
import '../../helpers/sizes.dart';

void main() {
  setUpAll(loadAppFonts);

  late PlayerHarness player;
  setUp(() => player = PlayerHarness());

  group('the chapters', () {
    /// The titles of the rows in sight.
    List<String> rows(WidgetTester tester) => [
      for (final paragraph in tester.renderObjectList<RenderParagraph>(
        find.descendant(of: playerChapters, matching: find.byType(RichText)),
      ))
        if (paragraph.text.toPlainText() case final title when title.startsWith('Chapter')) title,
    ];

    Color? colorOf(WidgetTester tester, String title) => tester
        .widget<Material>(
          find
              .ancestor(
                of: find.descendant(of: playerChapters, matching: find.text(title)),
                matching: find.byType(Material),
              )
              .first,
        )
        .color;

    testWidgets('open with the one that is read marked and in sight', (tester) async {
      final semantics = tester.ensureSemantics();
      await player.open(tester, const Size(1180, 820));
      expect(colorOf(tester, 'Chapter 26'), AppColors.light.spokenBackground);
      expect(colorOf(tester, 'Chapter 25'), Colors.transparent);
      final row = tester.getSemantics(
        find.descendant(of: playerChapters, matching: find.text('Chapter 26')),
      );
      expect(row.flagsCollection.isButton, isTrue);
      expect(row.label, '26\nChapter 26');
      expectInView(tester, find.descendant(of: playerChapters, matching: find.text('Chapter 26')));
      semantics.dispose();
    });

    testWidgets('a new chapter is marked and comes into sight', (tester) async {
      await player.open(tester, const Size(1180, 820));
      player.narrator.show(200, NarrationStatus.playing);
      await settle(tester);
      expect(colorOf(tester, 'Chapter 51'), AppColors.light.spokenBackground);
      expectInView(tester, find.descendant(of: playerChapters, matching: find.text('Chapter 51')));
    });

    Finder row(int chapter) =>
        find.descendant(of: playerChapters, matching: find.text('Chapter $chapter'));

    testWidgets('the one that is read stays in sight when the window gets lower', (tester) async {
      await player.open(tester, const Size(1180, 1000));
      player.narrator.show(160, NarrationStatus.playing);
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
      await player.open(tester, const Size(1180, 720));
      player.narrator.show(160, NarrationStatus.playing);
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
      await player.open(tester, const Size(1180, 1000));
      await tester.drag(playerChapters, const Offset(0, 3000));
      await settle(tester);
      expectInView(tester, row(1));
      tester.view.physicalSize = const Size(1180, 720);
      await settle(tester);
      expectInView(tester, row(1));
    });

    testWidgets('a new chapter leaves a list that was scrolled away', (tester) async {
      await player.open(tester, const Size(1180, 820));
      await tester.drag(playerChapters, const Offset(0, 3000));
      await settle(tester);
      player.narrator.show(164, NarrationStatus.playing);
      await settle(tester);
      expectInView(tester, row(1));
    });

    /// The voice reads on into [chapter].
    Future<void> readInto(WidgetTester tester, int chapter) async {
      player.narrator.show((chapter - 1) * 4, NarrationStatus.playing);
      await settle(tester);
    }

    testWidgets('a new chapter does not move the list under a finger, only once it is lifted', (
      tester,
    ) async {
      await player.open(tester, const Size(1180, 820));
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
      await player.open(tester, const Size(1180, 820));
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
        await player.open(tester, const Size(1180, 820));
        await tester.fling(playerChapters, offset, speed);
        await tester.pump(const Duration(milliseconds: 20));
        player.narrator.show(200, NarrationStatus.playing);
        await tester.pump();
        await tester.pump();
        final list = find.descendant(of: playerChapters, matching: find.byType(Scrollable));
        expect(tester.state<ScrollableState>(list).position.isScrollingNotifier.value, isTrue);
        expect(row(51).hitTestable(), findsNothing);
        await settle(tester);
        await settle(tester);
        expect(row(51).hitTestable(), follows ? findsOneWidget : findsNothing);
      });
    }

    testWidgets('a list dragged away during a new chapter stays where it is', (tester) async {
      await player.open(tester, const Size(1180, 820));
      final finger = await tester.startGesture(tester.getCenter(playerChapters));
      await finger.moveBy(const Offset(0, 30));
      await readInto(tester, 51);
      await finger.moveBy(const Offset(0, 3000));
      await finger.up();
      await settle(tester);
      expectInView(tester, row(1));
    });

    testWidgets('the first and the last one leave no gap', (tester) async {
      player.listening.books[1] = listeningBook(1, chapters: 60, place: 239);
      await player.open(tester, const Size(1180, 820));
      expect(rows(tester).last, 'Chapter 60');
      expect(rows(tester).length, greaterThan(12));
    });

    testWidgets('a book of thousands builds only what is seen', (tester) async {
      player.listening.books[1] = listeningBook(1, chapters: 3000, place: 11000);
      await player.open(tester, const Size(1180, 820));
      expect(rows(tester), contains('Chapter 2751'));
      expect(rows(tester).length, lessThan(40));
    });

    for (final play in [false, true]) {
      testWidgets('a tap opens one, ${play ? 'and the voice goes on' : 'paused'}', (tester) async {
        await player.open(tester, const Size(1180, 820));
        if (play) {
          player.narrator.show(101, NarrationStatus.playing);
          await settle(tester);
        }
        await tester.tap(find.descendant(of: playerChapters, matching: find.text('Chapter 28')));
        await settle(tester);
        expect(player.narrator.state.sentence, 27 * 4);
        expect(
          player.narrator.state.status,
          play ? NarrationStatus.preparing : NarrationStatus.paused,
        );
        expect(find.text('Chapter 28 of 60'), findsOneWidget);
        expectAtVoice(tester, 27 * 4);
      });
    }

    testWidgets('a tap leads the text there also when the listener has scrolled away', (
      tester,
    ) async {
      await player.open(tester, const Size(1180, 820));
      for (final (title, sentence) in [('Chapter 28', 108), ('Chapter 28', 108)]) {
        await tester.drag(playerText, const Offset(0, 900));
        await settle(tester);
        expect(find.text('Back to the voice'), findsOneWidget);
        await tester.tap(find.descendant(of: playerChapters, matching: find.text(title)));
        await settle(tester);
        expectAtVoice(tester, sentence);
      }
    });

    testWidgets('long titles take two lines', (tester) async {
      const title = 'Of the Shapes of Hearts, and what Mr. Allworthy did in the evening';
      final book = listeningBook(1, chapters: 3);
      player.listening.books[1] = ListeningBook(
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
      await player.open(tester, const Size(1180, 820));
      final row = find.descendant(of: playerChapters, matching: find.text(title)).first;
      expect(tester.getSize(row).height, closeTo(39, 1));
      expect(tester.takeException(), isNull);
    });
  });
}
