import 'dart:async';

import 'package:anyaudiobook/listening/widgets/listening_tools.dart';
import 'package:anyaudiobook/listening/widgets/player_icon.dart';
import 'package:anyaudiobook/narration/data/book_narrator.dart';
import 'package:flutter/rendering.dart' show RenderParagraph;
import 'package:flutter/semantics.dart' show SemanticsData;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ui/ui.dart' show AppColors;

import '../helpers/fake_listening.dart';
import '../helpers/fake_saved_places.dart';
import '../helpers/fonts.dart';
import '../helpers/in_view.dart';
import '../helpers/player.dart';
import '../helpers/pump_app.dart';
import '../helpers/sizes.dart';

const Size _phone = Size(390, 844);

// Found by semantics, which there are only within a test.
Finder get _button => find.bySemanticsLabel('Save place');
final Finder _placeIcon = find.byWidgetPredicate(
  (widget) =>
      widget is PlayerIcon &&
      const [PlayerIcons.place, PlayerIcons.placeSaved].contains(widget.icon),
);
Finder get _contents => find.bySemanticsLabel('Chapters and saved places');

void main() {
  setUpAll(loadAppFonts);

  late PlayerHarness player;
  setUp(() => player = PlayerHarness());

  final sheet = find.byType(BottomSheet);

  /// The voice reads [sentence] aloud.
  Future<void> read(WidgetTester tester, int sentence) async {
    player.narrator.show(sentence, NarrationStatus.playing);
    await settle(tester);
  }

  Future<void> openSaved(WidgetTester tester) async {
    await tester.tap(_contents);
    await settle(tester);
    await tester.tap(find.text('Saved places'));
    await settle(tester);
  }

  group('the button', () {
    testWidgets('saves the sentence, reads "Saved" on it, and takes the mark away again', (
      tester,
    ) async {
      final semantics = tester.ensureSemantics();
      await player.open(tester, _phone);
      SemanticsData data() => tester.getSemantics(_button).getSemanticsData();
      expect(find.text('Save place'), findsOneWidget);
      expect(data().value, 'Not saved');
      expect(data().flagsCollection.isButton, isTrue);

      await tester.tap(_button);
      await settle(tester);
      expect(player.places.places.keys, [101]);
      expect(find.text('Saved'), findsOneWidget);
      expect(find.text('Save place'), findsNothing);
      expect(data().value, 'Saved');

      await tester.tap(_button);
      await settle(tester);
      expect(player.places.places, isEmpty);
      expect(find.text('Save place'), findsOneWidget);
      semantics.dispose();
    });

    testWidgets('goes with the voice: "Saved" on a marked sentence only', (tester) async {
      player.places.places[103] = savedPlace(103);
      await player.open(tester, _phone);
      for (final (sentence, label) in const [
        (102, 'Save place'),
        (103, 'Saved'),
        (104, 'Save place'),
      ]) {
        await read(tester, sentence);
        expect(
          find.descendant(of: find.byType(ListeningTools), matching: find.text(label)),
          findsOneWidget,
          reason: '$sentence',
        );
      }
    });

    testWidgets('marks the sentence that was read when the finger went down', (tester) async {
      await player.open(tester, _phone);
      await read(tester, 101);
      final finger = await tester.startGesture(tester.getCenter(_button));
      await read(tester, 102);
      await finger.up();
      await settle(tester);
      expect(player.places.toggled, ['1: 101']);
      // The next one is not marked.
      expect(find.text('Save place'), findsOneWidget);
    });

    testWidgets('after a finger that slid away a screen reader marks the present sentence', (
      tester,
    ) async {
      final semantics = tester.ensureSemantics();
      await player.open(tester, _phone);
      await read(tester, 101);
      final finger = await tester.startGesture(tester.getCenter(_button));
      await tester.pump(const Duration(milliseconds: 200));
      await finger.moveBy(const Offset(0, -300));
      await finger.up();
      await read(tester, 102);
      expect(player.places.toggled, isEmpty);
      tester.semantics.tap(find.semantics.byLabel('Save place'));
      await settle(tester);
      expect(player.places.toggled, ['1: 102']);
      semantics.dispose();
    });

    testWidgets('after a finger that slid away the keyboard marks the present sentence', (
      tester,
    ) async {
      await player.open(tester, _phone);
      await read(tester, 101);
      final finger = await tester.startGesture(tester.getCenter(_button));
      await finger.moveBy(const Offset(0, -300));
      await finger.up();
      await read(tester, 102);
      final inkWell = find.ancestor(of: find.text('Save place'), matching: find.byType(InkWell));
      tester.widget<InkWell>(inkWell.first).onTap!();
      await settle(tester);
      expect(player.places.toggled, ['1: 102']);
    });

    testWidgets('a second tap while the first is being saved does not undo it', (tester) async {
      await player.open(tester, _phone);
      final gate = player.places.gate = Completer<void>();
      Color? color() => tester.widget<PlayerIcon>(_placeIcon).color;
      final before = color();
      await tester.tap(_button);
      await settle(tester);
      await tester.tap(_button);
      await settle(tester);
      // It is no greyer for that.
      expect(color(), before);
      expect(
        tester
            .widget<InkWell>(find.ancestor(of: _placeIcon, matching: find.byType(InkWell)).first)
            .onTap,
        isNotNull,
      );
      gate.complete();
      await settle(tester);
      expect(player.places.places.keys, [101]);
      expect(find.text('Saved'), findsOneWidget);
    });

    testWidgets('nor does one before the button shows what was saved', (tester) async {
      await player.open(tester, _phone);
      final first = player.places.gate = Completer<void>();
      await tester.tap(_button);
      await read(tester, 102);
      await tester.tap(_button);
      // The change of the next sentence is slow and keeps the news of the first one waiting.
      final second = player.places.gate = Completer<void>();
      first.complete();
      await read(tester, 101);
      expect(player.places.places.keys, [101]);
      expect(find.text('Save place'), findsOneWidget);
      await tester.tap(_button);
      second.complete();
      await settle(tester);
      expect(player.places.places.keys, [101, 102]);
      expect(find.text('Saved'), findsOneWidget);
    });

    testWidgets('says when the mark could not be changed, until the next try', (tester) async {
      await player.open(tester, _phone);
      player.places.failure = Exception('disk');
      await tester.tap(_button);
      await settle(tester);
      expect(find.textContaining('were not changed'), findsOneWidget);
      expect(find.text('Save place'), findsOneWidget);

      player.places.failure = null;
      await tester.tap(_button);
      await settle(tester);
      expect(find.textContaining('were not changed'), findsNothing);
      expect(find.text('Saved'), findsOneWidget);
    });
  });

  group('the message that a mark was not changed', () {
    final message = find.textContaining('were not changed');

    Future<void> fail(WidgetTester tester) async {
      player.places.failure = Exception('disk');
      await tester.tap(_button);
      await tester.pump();
      await tester.pump();
      expect(message, findsOneWidget);
    }

    testWidgets('while the voice reads on it can be read, and then goes', (tester) async {
      await player.open(tester, _phone);
      await read(tester, 101);
      await fail(tester);
      for (var sentence = 102; sentence < 109; sentence++) {
        player.narrator.show(sentence, NarrationStatus.playing);
        await tester.pump();
        await tester.pump(const Duration(seconds: 1));
        expect(message, findsOneWidget, reason: '$sentence');
      }
      await tester.pump(const Duration(seconds: 1));
      await tester.pump();
      expect(message, findsNothing);
    });

    testWidgets('stays for all of a long sentence', (tester) async {
      await player.open(tester, _phone);
      await read(tester, 101);
      await fail(tester);
      await tester.pump(const Duration(seconds: 30));
      expect(message, findsOneWidget);
      player.narrator.show(102, NarrationStatus.playing);
      await tester.pump();
      await tester.pump();
      expect(message, findsNothing);
    });

    testWidgets('stays while paused, until the listener goes on', (tester) async {
      await player.open(tester, _phone);
      await fail(tester);
      await tester.pump(const Duration(minutes: 5));
      expect(message, findsOneWidget);
      await tester.tap(find.bySemanticsLabel('Next sentence'));
      await settle(tester);
      expect(message, findsNothing);
    });

    testWidgets('of a second failure has its own time', (tester) async {
      await player.open(tester, _phone);
      await fail(tester);
      await tester.pump(const Duration(seconds: 7));
      await fail(tester);
      player.narrator.show(102, NarrationStatus.playing);
      await tester.pump();
      await tester.pump(const Duration(seconds: 7));
      expect(message, findsOneWidget);
      await tester.pump(const Duration(seconds: 1));
      await tester.pump();
      expect(message, findsNothing);
    });
  });

  testWidgets('five tools have room in the row of the smallest phone', (tester) async {
    for (final locale in languages) {
      final ru = locale.languageCode == 'ru';
      setLargeText(tester, const Size(360, 640), locale);
      await player.open(tester, const Size(360, 640));
      final tools = find.byType(ListeningTools);
      final centers = <double>[];
      for (final word
          in ru
              ? const ['Скорость', 'Таймер', 'Нора', 'Заметка', 'Сохранить']
              : const ['Speed', 'Timer', 'Nora', 'Note', 'Save place']) {
        final label = find.descendant(of: tools, matching: find.text(word));
        expectInView(tester, label);
        centers.add(tester.getCenter(label).dy);
        // Shrunk to its part of the row, a word is no smaller than on a phone without large text.
        expect(tester.getRect(label).height, greaterThanOrEqualTo(11.5), reason: '$locale $word');
      }
      // In one row; a word that is shrunk stands a little higher.
      expect(centers, everyElement(closeTo(centers.first, 4)), reason: '$locale');
      await tester.pumpWidget(const SizedBox());
    }
  });

  group('on a phone', () {
    for (final play in [false, true]) {
      testWidgets('a chapter opens from the sheet, ${play ? 'the voice goes on' : 'paused'}', (
        tester,
      ) async {
        await player.open(tester, _phone);
        if (play) await read(tester, 101);
        await tester.tap(_contents);
        await settle(tester);
        final row = find.descendant(of: playerChapters, matching: find.text('Chapter 26'));
        expectInView(tester, row);
        expect(
          tester
              .widget<Material>(find.ancestor(of: row, matching: find.byType(Material)).first)
              .color,
          AppColors.light.spokenBackground,
        );

        await tester.tap(find.descendant(of: playerChapters, matching: find.text('Chapter 28')));
        await settle(tester);
        expect(sheet, findsNothing);
        expect(player.narrator.state.sentence, 108);
        expect(
          player.narrator.state.status,
          play ? NarrationStatus.preparing : NarrationStatus.paused,
        );
        expectAtVoice(tester, 108);
      });

      testWidgets('so does a saved place, ${play ? 'the voice goes on' : 'paused'}', (
        tester,
      ) async {
        for (final sentence in const [230, 7, 110]) {
          player.places.places[sentence] = savedPlace(sentence);
        }
        await player.open(tester, _phone);
        if (play) await read(tester, 101);
        // Also when the listener has scrolled away.
        await tester.drag(playerText, const Offset(0, 600));
        await settle(tester);
        await openSaved(tester);
        final tops = [
          for (final sentence in const [7, 110, 230])
            tester
                .getTopLeft(find.descendant(of: sheet, matching: find.text('Sentence $sentence.')))
                .dy,
        ];
        expect(tops, [...tops]..sort());
        for (final chapter in const ['Chapter 2', 'Chapter 28', 'Chapter 58']) {
          expect(find.descendant(of: sheet, matching: find.text(chapter)), findsOneWidget);
        }

        await tester.tap(find.descendant(of: sheet, matching: find.text('Sentence 110.')));
        await settle(tester);
        expect(sheet, findsNothing);
        expect(player.narrator.state.sentence, 110);
        expect(
          player.narrator.state.status,
          play ? NarrationStatus.preparing : NarrationStatus.paused,
        );
        expectAtVoice(tester, 110);
        expect(find.text('Saved'), findsOneWidget);
      });
    }

    testWidgets('without a saved place the sheet says how to make one', (tester) async {
      await player.open(tester, _phone);
      await openSaved(tester);
      expect(find.textContaining('Press “Save place” while you listen'), findsOneWidget);
    });

    testWidgets('places that could not be read can be asked for again', (tester) async {
      player.places
        ..places[7] = savedPlace(7)
        ..watchFailure = Exception('database');
      await player.open(tester, _phone);
      // It is not known whether the sentence is marked.
      expect(
        tester
            .widget<InkWell>(
              find.ancestor(of: find.text('Save place'), matching: find.byType(InkWell)).first,
            )
            .onTap,
        isNull,
      );
      await openSaved(tester);
      expect(find.text('Something went wrong'), findsOneWidget);
      player.places.watchFailure = null;
      await tester.tap(find.text('Try again'));
      await settle(tester);
      expect(find.descendant(of: sheet, matching: find.text('Sentence 7.')), findsOneWidget);
    });

    testWidgets('the open sheet goes with the voice', (tester) async {
      await player.open(tester, _phone);
      await read(tester, 101);
      await tester.tap(_contents);
      await settle(tester);
      await read(tester, 160);
      expectInView(tester, find.descendant(of: sheet, matching: find.text('Chapter 41')));
    });

    testWidgets('the open sheet stays when the window changes its shape, and works', (
      tester,
    ) async {
      player.places.places[7] = savedPlace(7);
      await player.open(tester, _phone);
      await openSaved(tester);
      final place = find.descendant(of: sheet, matching: find.text('Sentence 7.'));
      for (final (size, fold) in const <(Size, Rect?)>[
        (Size(951, 669), null),
        (Size(951, 669), Rect.fromLTWH(475, 0, 0, 669)),
        (Size(411, 960), Rect.fromLTWH(0, 480, 411, 0)),
        (Size(669, 951), Rect.fromLTWH(334, 0, 0, 951)),
        (Size(1180, 820), null),
        (Size(844, 390), null),
      ]) {
        setWindow(tester, size);
        tester.view.displayFeatures = [if (fold != null) halfOpenFold(fold)];
        await settle(tester);
        expect(tester.takeException(), isNull, reason: '$size');
        expectInView(tester, place);
        if (fold != null) expectClearOf(tester, fold);
      }
      await tester.tap(place);
      await settle(tester);
      expect(sheet, findsNothing);
      expect(player.narrator.state.sentence, 7);
      expectAtVoice(tester, 7);
    });
  });

  for (final size in const [Size(951, 669), Size(832, 750), Size(1180, 820), Size(1440, 900)]) {
    testWidgets('$size: saved places are under the notes, and stay there after a tap', (
      tester,
    ) async {
      player.places.places[7] = savedPlace(7);
      await player.open(tester, size);
      expect(_contents, findsNothing);
      await tester.tap(_button);
      await settle(tester);
      final places = [
        for (final sentence in const [7, 101])
          find.descendant(of: playerNotes, matching: find.text('Sentence $sentence.')),
      ];
      final heading = find.descendant(
        of: playerNotes,
        matching: find.text('Saved places in this book'),
      );
      expect(tester.getSemantics(heading).flagsCollection.isHeader, isTrue);
      expect(tester.getTopLeft(heading).dy, lessThan(tester.getTopLeft(places[0]).dy));
      expect(tester.getTopLeft(places[0]).dy, lessThan(tester.getTopLeft(places[1]).dy));
      expect(find.descendant(of: playerNotes, matching: find.text('Chapter 26')), findsOneWidget);

      await tester.tap(places[0]);
      await settle(tester);
      expect(player.narrator.state.sentence, 7);
      expectAtVoice(tester, 7);
      expect(places[0], findsOneWidget);
    });
  }

  testWidgets('a pane without saved places says how to make one', (tester) async {
    await player.open(tester, const Size(1180, 820));
    expect(
      find.descendant(of: playerNotes, matching: find.textContaining('Press “Save place”')),
      findsOneWidget,
    );
    expect(find.text('Saved places in this book'), findsOneWidget);
  });

  testWidgets('quotes run in the direction of the text of the book', (tester) async {
    for (final (language, words, direction) in const [
      ('ar', 'مرحبا بالعالم.', TextDirection.rtl),
      // The language is not known: the words tell.
      ('na', 'مرحبا بالعالم.', TextDirection.rtl),
      ('en', 'Good morning.', TextDirection.ltr),
    ]) {
      player = PlayerHarness(
        book: bookOf([
          [words, words],
        ], language: language),
      );
      player.places.places[0] = savedPlace(0, quote: words);
      void expectDirection(Finder around) {
        final quote = find.descendant(of: around, matching: find.text(words));
        expect(tester.widget<Text>(quote).textDirection, direction, reason: language);
        // A short one starts at the side it is read from.
        final lines = tester.renderObject<RenderParagraph>(
          find.descendant(of: quote, matching: find.byType(RichText)),
        );
        final box = lines
            .getBoxesForSelection(TextSelection(baseOffset: 0, extentOffset: words.length))
            .first;
        final start = tester.getRect(quote).left + box.left;
        final chapter = tester.getRect(
          find.descendant(of: around, matching: find.text('Chapter 1')),
        );
        expect(
          start,
          direction == TextDirection.rtl
              ? greaterThan(chapter.left + 50)
              : closeTo(chapter.left, 1),
          reason: language,
        );
      }

      await player.open(tester, const Size(1180, 820));
      expectDirection(playerNotes);
      setWindow(tester, _phone);
      await settle(tester);
      await openSaved(tester);
      expectDirection(sheet);
      await tester.pumpWidget(const SizedBox());
    }
  });

  testWidgets('thousands of saved places build only what is seen', (tester) async {
    for (var sentence = 0; sentence < 240; sentence++) {
      player.places.places[sentence] = savedPlace(sentence);
    }
    await player.open(tester, _phone);
    await openSaved(tester);
    expect(
      find.descendant(of: sheet, matching: find.textContaining('Sentence')).evaluate().length,
      lessThan(20),
    );
  });
}
