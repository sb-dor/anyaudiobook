import 'package:anyaudiobook/listening/widgets/book_text_view.dart';
import 'package:anyaudiobook/narration/data/book_narrator.dart';
import 'package:anyaudiobook/note_editing/widgets/note_editing_sheet.dart';
import 'package:anyaudiobook/notes/widgets/note_card.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../helpers/fake_notes.dart';
import '../helpers/fonts.dart';
import '../helpers/in_view.dart';
import '../helpers/player.dart';
import '../helpers/sizes.dart';

final Finder _sheet = find.byType(NoteEditingSheet);

Finder _inPane(String text) => find.descendant(of: playerNotes, matching: find.text(text));

void main() {
  setUpAll(loadAppFonts);

  late PlayerHarness player;
  setUp(() {
    player = PlayerHarness();
    // Chapter 26 has the sentences 100 to 103.
    player.notes.notes.addAll([bookNote(99), bookNote(100), bookNote(103), bookNote(104)]);
  });

  bool reads() => player.dependencies.listeningBloc.state.data.isPlaying;

  Set<int> noted(WidgetTester tester) => tester.widget<BookTextView>(playerText).noted;

  testWidgets('sentences with a note are marked in the text, a new one at once', (tester) async {
    player.notes.notes.add(bookNote(101, bookId: 2));
    await player.open(tester, const Size(390, 844));
    expect(noted(tester), {99, 100, 103, 104});
    await tester.tap(find.text('Note'));
    await settle(tester);
    await tester.enterText(find.byType(TextField), 'a thought');
    await tester.pump();
    await tester.tap(find.text('Save note'));
    await settle(tester);
    expect(noted(tester), {99, 100, 101, 103, 104});
  });

  for (final size in const [Size(951, 669), Size(832, 750), Size(1180, 820), Size(1440, 900)]) {
    group('beside the text at $size', () {
      testWidgets('are the notes of the chapter that is read, over the saved places', (
        tester,
      ) async {
        await player.open(tester, size);
        expect(find.byType(NoteCard), findsNWidgets(2));
        final first = _inPane('A thought about 100');
        final second = _inPane('A thought about 103');
        expectInView(tester, first);
        expect(tester.getTopLeft(first).dy, lessThan(tester.getTopLeft(second).dy));
        expect(_inPane('Sentence 100.'), findsOneWidget);
        expect(
          tester.getTopLeft(second).dy,
          lessThan(tester.getTopLeft(find.text('Saved places in this book')).dy),
        );

        // The voice goes on into the next chapter.
        player.narrator.show(104, NarrationStatus.playing);
        await settle(tester);
        expect(first, findsNothing);
        expect(_inPane('A thought about 104'), findsOneWidget);
        player.narrator.show(120, NarrationStatus.playing);
        await settle(tester);
        expect(find.byType(NoteCard), findsNothing);
        expect(_inPane('No notes in this chapter yet'), findsOneWidget);
      });

      testWidgets('a tap on one opens it, without the keyboard, and the voice waits', (
        tester,
      ) async {
        await player.open(tester, size);
        player.narrator.show(101, NarrationStatus.playing);
        await settle(tester);
        await tester.tap(_inPane('A thought about 100'));
        await settle(tester);
        expect(_sheet, findsOneWidget);
        expect(find.text('Edit note'), findsOneWidget);
        expect(tester.testTextInput.isVisible, isFalse);
        expect(reads(), isFalse);
        await tester.enterText(find.byType(TextField), 'better');
        await tester.pump();
        await tester.tap(find.text('Save note'));
        await settle(tester);
        expect(_inPane('better'), findsOneWidget);
        expect(reads(), isTrue);
        // The voice stays where it was.
        expect(player.narrator.state.sentence, 101);
      });

      testWidgets('"Play from here" reads its sentence', (tester) async {
        await player.open(tester, size);
        await tester.drag(playerText, const Offset(0, 600));
        await settle(tester);
        final play = find.descendant(
          of: find.byWidgetPredicate((widget) => widget is NoteCard && widget.note.sentence == 103),
          matching: find.text('Play from here'),
        );
        await tester.ensureVisible(play);
        await settle(tester);
        await tester.tap(play);
        await settle(tester);
        expect(_sheet, findsNothing);
        expect(player.narrator.state.sentence, 103);
        expect(reads(), isTrue);
        expectAtVoice(tester, 103);
        // It is the one page still, with the same text.
        expect(player.listening.opened, [1]);
      });
    });
  }

  testWidgets('without the voices "Play from here" shows the sentence', (tester) async {
    player.voices.directory = null;
    await player.open(tester, const Size(1180, 820));
    final play = _inPane('Play from here').first;
    await tester.tap(play);
    await settle(tester);
    expect(player.narrator.state.sentence, 100);
    expect(reads(), isFalse);
  });

  testWidgets('notes that could not be read can be asked for again', (tester) async {
    player.notes.watchFailure = Exception('disk');
    await player.open(tester, const Size(1180, 820));
    expect(find.byType(NoteCard), findsNothing);
    expect(_inPane('No notes in this chapter yet'), findsNothing);
    player.notes.watchFailure = null;
    await tester.tap(_inPane('Try again'));
    await settle(tester);
    expect(find.byType(NoteCard), findsNWidgets(2));
  });

  testWidgets('a card has two things to do for a screen reader', (tester) async {
    final semantics = tester.ensureSemantics();
    await player.open(tester, const Size(1180, 820));
    final card = find.byType(NoteCard).first;
    final names = [
      for (final node in tester.semantics.simulatedAccessibilityTraversal()) node.label,
    ];
    expect(
      names,
      containsAllInOrder(['Sentence 100.\nA thought about 100', 'Chapter 26', 'Play from here']),
    );
    expect(
      tester.getSemantics(find.descendant(of: card, matching: find.text('A thought about 100'))),
      isSemantics(isButton: true, hasTapAction: true),
    );
    await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
    await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
    semantics.dispose();
  });

  testWidgets('very long words leave the end of a card in reach', (tester) async {
    player.notes.notes
      ..clear()
      ..add(bookNote(100, quote: 'All emotions. ' * 200, content: 'Watson says this. ' * 250));
    await player.open(tester, const Size(1180, 820));
    expect(tester.takeException(), isNull);
    expect(tester.getSize(find.byType(NoteCard)).height, lessThan(500));
    expectInView(tester, _inPane('Play from here'));
  });
}
