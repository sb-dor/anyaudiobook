import 'package:anyaudiobook/initialization/models/dependencies.dart';
import 'package:anyaudiobook/listening/widgets/listening_screen.dart';
import 'package:anyaudiobook/note_editing/widgets/note_editing_sheet.dart';
import 'package:anyaudiobook/notes/models/note_passage.dart';
import 'package:anyaudiobook/notes/widgets/note_card.dart';
import 'package:anyaudiobook/notes/widgets/note_detail.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ui/ui.dart' show AppColors;

import '../helpers/fake_library.dart';
import '../helpers/fake_listening.dart';
import '../helpers/fake_notes.dart';
import '../helpers/fake_voice_download.dart';
import '../helpers/fonts.dart';
import '../helpers/in_view.dart';
import '../helpers/player.dart';
import '../helpers/pump_app.dart';
import '../helpers/sizes.dart';

const Size _phone = Size(390, 844);
const Size _tablet = Size(1180, 820);

final Finder _sheet = find.byType(NoteEditingSheet);
final Finder _detail = find.byType(NoteDetail);

void main() {
  setUpAll(loadAppFonts);

  late FakeNotes notes;
  late FakeNarrator narrator;
  late FakeListeningRepository listening;
  late Dependencies app;

  setUp(() {
    notes = FakeNotes([bookNote(1), bookNote(6), bookNote(2, bookId: 2, bookTitle: 'Persuasion')]);
    narrator = FakeNarrator();
    listening = FakeListeningRepository([listeningBook(1), listeningBook(2, title: 'Persuasion')]);
  });

  bool reads() => app.listeningBloc.state.data.isPlaying;

  Future<void> open(WidgetTester tester, Size window, {Rect? fold}) async {
    setWindow(tester, window);
    tester.view.displayFeatures = [if (fold != null) halfOpenFold(fold)];
    app = await pumpApp(
      tester,
      library: FakeLibraryRepository([libraryBook(1), libraryBook(2)]),
      voices: FakeVoiceDownloadRepository(directory: '/voices'),
      narrator: narrator,
      listening: listening,
      notes: notes,
    );
    await tester.tap(find.text('Notes').last);
    await settle(tester);
  }

  Finder card(int id) =>
      find.byWidgetPredicate((widget) => widget is NoteCard && widget.note.id == id);
  Finder inCard(int id, String text) => find.descendant(of: card(id), matching: find.text(text));
  Finder inDetail(String text) => find.descendant(of: _detail, matching: find.text(text));

  testWidgets('without a note it says how to write one', (tester) async {
    notes.notes.clear();
    for (final size in const [_phone, _tablet]) {
      await open(tester, size);
      expectInView(tester, find.textContaining('Press “Note” while you listen'));
      expect(_detail, findsNothing);
      await tester.pumpWidget(const SizedBox());
    }
  });

  testWidgets('notes that could not be read can be asked for again', (tester) async {
    notes.watchFailure = Exception('disk');
    await open(tester, _phone);
    expect(find.text('Something went wrong'), findsOneWidget);
    notes.watchFailure = null;
    await tester.tap(find.text('Try again'));
    await settle(tester);
    expect(card(1001), findsOneWidget);
  });

  group('on a phone', () {
    testWidgets('the notes stand by book, each book named once', (tester) async {
      await open(tester, _phone);
      final list = find.byType(Scrollable).hitTestable().last;
      final tops = <double>[];
      for (final finder in [
        find.text('Emma'),
        card(1001),
        card(1006),
        find.text('Persuasion'),
        card(2002),
      ]) {
        await tester.scrollUntilVisible(finder, 100, scrollable: list);
        expect(finder, findsOneWidget);
        tops.add(
          tester.getTopLeft(finder).dy + tester.state<ScrollableState>(list).position.pixels,
        );
      }
      expect(tops, [...tops]..sort());
      expect(inCard(2002, 'Chapter 1'), findsOneWidget);
      expect(_detail, findsNothing);
    });

    testWidgets('a tap opens a note, to be read, changed and saved', (tester) async {
      await open(tester, _phone);
      await tester.tap(inCard(1006, 'A thought about 6'));
      await settle(tester);
      expect(find.text('Edit note'), findsOneWidget);
      expect(tester.testTextInput.isVisible, isFalse);
      // The book is not open: no voice waits.
      expect(find.textContaining('waits while you write'), findsNothing);
      await tester.enterText(find.byType(TextField), 'better');
      await tester.pump();
      await tester.tap(find.text('Save note'));
      await settle(tester);
      expect(_sheet, findsNothing);
      expect(inCard(1006, 'better'), findsOneWidget);
      expect(reads(), isFalse);
    });

    testWidgets('a note is deleted from its sheet, and the last one leaves the words', (
      tester,
    ) async {
      notes.notes.removeRange(1, 3);
      await open(tester, _phone);
      await tester.tap(inCard(1001, 'A thought about 1'));
      await settle(tester);
      await tester.ensureVisible(find.text('Delete'));
      await tester.tap(find.text('Delete'));
      await settle(tester);
      await tester.tap(find.widgetWithText(TextButton, 'Delete'));
      await settle(tester);
      expect(_sheet, findsNothing);
      expect(find.textContaining('No notes yet'), findsOneWidget);
    });
  });

  group('"Play from here"', () {
    for (final size in const [_phone, _tablet]) {
      testWidgets('at $size opens the book there and reads', (tester) async {
        await open(tester, size);
        await tester.tap(inCard(1006, 'Play from here'));
        await settle(tester);
        expect(tester.widget<ListeningScreen>(find.byType(ListeningScreen)).bookId, 1);
        expect(narrator.state.sentence, 6);
        expect(reads(), isTrue);
        expectAtVoice(tester, 6);
      });
    }

    testWidgets('goes on in the same player when the book is open already', (tester) async {
      await open(tester, _phone);
      await tester.tap(inCard(1006, 'Play from here'));
      await settle(tester);
      await tester.tap(find.byTooltip('Back'));
      await settle(tester);
      expect(reads(), isTrue);
      await tester.tap(inCard(1001, 'Play from here'));
      await settle(tester);
      expect(listening.opened, [1]);
      expect(narrator.state.sentence, 1);
      expect(reads(), isTrue);
      expect(find.byType(ListeningScreen, skipOffstage: false), findsOneWidget);
      // The text goes from the old place to the new one.
      await settle(tester);
      expectAtVoice(tester, 1);
    });
  });

  group('beside the list', () {
    testWidgets('at 1180 by 820 stands the note, in its passage', (tester) async {
      await open(tester, _tablet);
      expect(tester.getSize(find.byType(NoteCard).first).width, 420 - 48);
      expect(tester.getRect(_detail).left, greaterThan(tester.getRect(card(1001)).right));
      // The first one, until another is chosen.
      expect(inDetail('A thought about 1'), findsOneWidget);
      expect(tester.widget<NoteCard>(card(1001)).isSelected, isTrue);

      await tester.tap(inCard(1006, 'A thought about 6'));
      await settle(tester);
      expect(_sheet, findsNothing);
      expect(tester.widget<NoteCard>(card(1001)).isSelected, isFalse);
      expect(tester.widget<NoteCard>(card(1006)).isSelected, isTrue);
      expectInView(tester, inDetail('A thought about 6'));
      expect(inDetail('Chapter 2, A Scandal in Bohemia'), findsOneWidget);
      final passage = inDetail('Before it. Sentence 6. After it.');
      expectInView(tester, passage);
      final marked = <String>[];
      tester.widget<Text>(passage).textSpan!.visitChildren((span) {
        if (span is TextSpan && span.style?.backgroundColor == AppColors.light.noteBackground) {
          marked.add(span.text!);
        }
        return true;
      });
      expect(marked, ['Sentence 6.']);
    });

    testWidgets('the chapter is not said twice, and a passage may be missing', (tester) async {
      for (final (title, line) in const [
        ('Chapter 1', 'Chapter 1'),
        ('chapter 1. The Eyrie', 'chapter 1. The Eyrie'),
        ('', 'Chapter 1'),
        ('Loomings', 'Chapter 1, Loomings'),
        // A title page or a preface counts too, so the book's own number is another.
        ('Chapter 7', 'Chapter 7'),
        ('CHAPTER XII. A Biscay Whaler', 'CHAPTER XII. A Biscay Whaler'),
        ('Chapter Two: The Pier', 'Chapter Two: The Pier'),
        ('Глава 7', 'Глава 7'),
        ('Глава IV. Ночь', 'Глава IV. Ночь'),
        ('ГЛАВА ПЕРВАЯ', 'ГЛАВА ПЕРВАЯ'),
        ('7. The Pier', '7. The Pier'),
        ('12', '12'),
        // No number of a chapter.
        ('Chapter and Verse', 'Chapter 1, Chapter and Verse'),
        ('Глава семьи', 'Chapter 1, Глава семьи'),
        ('I was young', 'Chapter 1, I was young'),
        ('221B Baker Street', 'Chapter 1, 221B Baker Street'),
      ]) {
        notes.around = NotePassage(chapterTitle: title, before: '', after: '');
        await open(tester, _tablet);
        expect(inDetail(line), findsOneWidget);
        expect(inDetail('Sentence 1.'), findsOneWidget);
        await tester.pumpWidget(const SizedBox());
      }
      notes.passageFailure = Exception('disk');
      await open(tester, _tablet);
      expect(inDetail('Chapter 1'), findsOneWidget);
      expect(inDetail('Sentence 1.'), findsOneWidget);
    });

    testWidgets('it is played, edited and deleted; the next one takes its place', (tester) async {
      await open(tester, _tablet);
      await tester.tap(inCard(1006, 'A thought about 6'));
      await settle(tester);

      await tester.tap(inDetail('Edit'));
      await settle(tester);
      expect(tester.testTextInput.isVisible, isTrue);
      await tester.enterText(find.byType(TextField), 'better');
      await tester.pump();
      await tester.tap(find.text('Save note'));
      await settle(tester);
      expect(inDetail('better'), findsOneWidget);
      expect(inCard(1006, 'better'), findsOneWidget);

      await tester.tap(inDetail('Delete'));
      await settle(tester);
      await tester.tap(find.widgetWithText(TextButton, 'Cancel'));
      await settle(tester);
      expect(inDetail('better'), findsOneWidget);
      await tester.tap(inDetail('Delete'));
      await settle(tester);
      await tester.tap(find.widgetWithText(TextButton, 'Delete'));
      await settle(tester);
      expect(card(1006), findsNothing);
      expect(inDetail('A thought about 2'), findsOneWidget);
      expect(tester.widget<NoteCard>(card(2002)).isSelected, isTrue);

      await tester.tap(inDetail('Play from here'));
      await settle(tester);
      expect(tester.widget<ListeningScreen>(find.byType(ListeningScreen)).bookId, 2);
      expect(narrator.state.sentence, 2);
      expect(reads(), isTrue);
    });

    testWidgets('the last note gone, the words are left', (tester) async {
      notes.notes.removeRange(1, 3);
      await open(tester, _tablet);
      await tester.tap(inDetail('Delete'));
      await settle(tester);
      await tester.tap(find.widgetWithText(TextButton, 'Delete'));
      await settle(tester);
      expect(_detail, findsNothing);
      expect(find.textContaining('No notes yet'), findsOneWidget);
    });

    testWidgets('the chosen note stays when the window changes its shape', (tester) async {
      await open(tester, _tablet);
      await tester.tap(inCard(1006, 'A thought about 6'));
      await settle(tester);
      setWindow(tester, _phone);
      await settle(tester);
      expect(_detail, findsNothing);
      setWindow(tester, const Size(951, 669));
      await settle(tester);
      expect(inDetail('A thought about 6'), findsOneWidget);
    });

    for (final (size, fold) in const <(Size, Rect?)>[
      (Size(951, 669), null),
      (Size(832, 750), Rect.fromLTWH(416, 0, 0, 750)),
      (Size(1440, 900), null),
    ]) {
      testWidgets('it stands in the other half at $size, fold $fold', (tester) async {
        await open(tester, size, fold: fold);
        expect(_detail, findsOneWidget);
        expectInView(tester, inDetail('A thought about 1'));
        final list = tester.getRect(card(1001));
        final detail = tester.getRect(_detail);
        expect(detail.left, greaterThanOrEqualTo(list.right));
        if (fold != null) {
          expectClearOf(tester, fold);
          expect(detail.left, greaterThanOrEqualTo(fold.right));
        }
      });
    }

    testWidgets('over a fold that runs across, the note stands below it', (tester) async {
      const fold = Rect.fromLTWH(0, 480, 411, 0);
      await open(tester, const Size(411, 960), fold: fold);
      expectClearOf(tester, fold);
      expect(tester.getRect(card(1001)).top, lessThan(fold.top));
      expect(tester.getRect(_detail).top, greaterThanOrEqualTo(fold.bottom));
    });

    testWidgets('where there is no room below such a fold, a tap opens the sheet', (tester) async {
      const fold = Rect.fromLTWH(0, 400, 390, 0);
      await open(tester, const Size(390, 640), fold: fold);
      expect(_detail, findsNothing);
      await tester.tap(inCard(1001, 'A thought about 1'));
      await settle(tester);
      expect(_sheet, findsOneWidget);
      expectClearOf(tester, fold);
    });
  });

  testWidgets('of five hundred notes in ten books only those in sight are built', (tester) async {
    notes.notes
      ..clear()
      ..addAll([
        for (var book = 1; book <= 10; book++)
          for (var sentence = 0; sentence < 50; sentence++)
            bookNote(
              sentence,
              id: book * 100 + sentence,
              bookId: book,
              bookTitle: 'Book $book',
              content: 'Watson says this first. ' * 200,
            ),
      ]);
    for (final size in const [_phone, _tablet]) {
      await open(tester, size);
      expect(find.byType(NoteCard).evaluate().length, lessThan(12));
      final list = find.ancestor(of: card(100), matching: find.byType(Scrollable)).first;
      final position = tester.state<ScrollableState>(list).position;
      // The length is an estimate until the end is laid out.
      for (var i = 0; i < 20 && position.pixels != position.maxScrollExtent; i++) {
        position.jumpTo(position.maxScrollExtent);
        await tester.pump();
      }
      expectInView(tester, inCard(1049, 'Play from here'));
      expect(find.byType(NoteCard).evaluate().length, lessThan(12));
      await tester.pumpWidget(const SizedBox());
    }
  });

  testWidgets('words from right to left stand at the right', (tester) async {
    notes.notes
      ..clear()
      ..add(bookNote(1, quote: 'שלום.', content: 'מחשבה'));
    notes.around = const NotePassage(chapterTitle: 'אחת', before: 'לפני.', after: 'אחרי.');
    await open(tester, _tablet);
    for (final text in [
      inCard(1001, 'שלום.'),
      inCard(1001, 'מחשבה'),
      inDetail('לפני. שלום. אחרי.'),
      inDetail('מחשבה'),
    ]) {
      expect(tester.widget<Text>(text).textDirection, TextDirection.rtl, reason: '$text');
    }
  });

  testWidgets('a screen reader hears the books as headings and which note is chosen', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    await open(tester, _tablet);
    expect(tester.getSemantics(find.text('Emma')), isSemantics(isHeader: true));
    expect(
      tester.getSemantics(inCard(1001, 'A thought about 1')),
      isSemantics(isButton: true, hasSelectedState: true, isSelected: true),
    );
    final names = [
      for (final node in tester.semantics.simulatedAccessibilityTraversal()) node.label,
    ];
    expect(
      names,
      containsAllInOrder([
        'Emma',
        'Sentence 1.\nA thought about 1',
        'Chapter 1',
        'Play from here',
        'Persuasion',
        'Chapter 1, A Scandal in Bohemia',
        'Before it. Sentence 1. After it.',
        'Your note',
        'A thought about 1',
        'Play from here',
        'Edit',
        'Delete',
      ]),
    );
    await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
    await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
    semantics.dispose();
  });
}
