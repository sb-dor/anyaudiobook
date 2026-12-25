import 'dart:async';

import 'package:anyaudiobook/narration/data/book_narrator.dart';
import 'package:anyaudiobook/note_deletion/widgets/note_deletion_config_widget.dart';
import 'package:anyaudiobook/note_editing/widgets/note_editing_sheet.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../helpers/fake_notes.dart';
import '../helpers/fonts.dart';
import '../helpers/in_view.dart';
import '../helpers/player.dart';
import '../helpers/sizes.dart';

final Finder _sheet = find.byType(NoteEditingSheet);
final Finder _question = find.byType(AlertDialog);
final Finder _yes = find.descendant(of: _question, matching: find.text('Delete'));

void main() {
  setUpAll(loadAppFonts);

  late PlayerHarness player;

  setUp(() {
    player = PlayerHarness();
    player.notes.notes.addAll([
      bookNote(101, id: 7, content: 'an old thought'),
      bookNote(102, id: 8),
    ]);
  });

  bool reads() => player.dependencies.listeningBloc.state.data.isPlaying;

  /// Opens the note of the sentence that is read, and asks for its deletion.
  Future<void> ask(WidgetTester tester) async {
    await player.open(tester, const Size(390, 844));
    player.narrator.show(101, NarrationStatus.playing);
    await settle(tester);
    await tester.tap(find.text('Note'));
    await settle(tester);
    await tester.ensureVisible(find.text('Delete'));
    await settle(tester);
    await tester.tap(find.text('Delete'));
    await settle(tester);
  }

  testWidgets('a new note has nothing to delete', (tester) async {
    player.notes.notes.clear();
    await player.open(tester, const Size(390, 844));
    await tester.tap(find.text('Note'));
    await settle(tester);
    expect(_sheet, findsOneWidget);
    expect(find.text('Delete'), findsNothing);
  });

  testWidgets('asks first; a no leaves the note, and what was typed', (tester) async {
    await ask(tester);
    expect(find.text('Delete this note?'), findsOneWidget);
    expect(find.text('What you wrote will be gone. The book stays as it is.'), findsOneWidget);
    expect(player.notes.deleted, isEmpty);
    await tester.tap(find.text('Cancel'));
    await settle(tester);
    expect(_question, findsNothing);
    expect(find.text('an old thought'), findsOneWidget);
    expect(player.notes.notes, hasLength(2));
    expect(reads(), isFalse);
  });

  testWidgets('a yes deletes the note, closes its sheet, and the voice goes on', (tester) async {
    await ask(tester);
    // What is typed goes with it, without a second question.
    await tester.enterText(find.byType(TextField), 'more');
    await tester.pump();
    await tester.tap(_yes);
    await settle(tester);
    expect(_question, findsNothing);
    expect(_sheet, findsNothing);
    expect(playerText, findsOneWidget);
    expect(player.notes.deleted, [7]);
    expect(player.notes.notes.single.id, 8);
    expect(reads(), isTrue);
  });

  testWidgets('it cannot be left while the note is deleted, and two taps delete once', (
    tester,
  ) async {
    final gate = player.notes.gate = Completer<void>();
    await ask(tester);
    await tester.tap(_yes);
    await tester.tap(_yes);
    await tester.pump();
    await tester.binding.handlePopRoute();
    await settle(tester);
    expect(_question, findsOneWidget);
    gate.complete();
    await settle(tester);
    expect(_sheet, findsNothing);
    expect(player.notes.deleted, [7]);
  });

  testWidgets('a failure is said, and can be tried again', (tester) async {
    player.notes.deleteFailure = Exception('disk');
    await ask(tester);
    await tester.tap(_yes);
    await settle(tester);
    expectInView(tester, find.textContaining('The note was not deleted'));
    expect(_sheet, findsOneWidget);
    player.notes.deleteFailure = null;
    await tester.tap(_yes);
    await settle(tester);
    expect(_sheet, findsNothing);
    expect(player.notes.notes.single.id, 8);
  });

  testWidgets('tells the one who asked whether the note is gone', (tester) async {
    await player.open(tester, const Size(390, 844));
    final answers = <bool>[];
    Future<void> show() async =>
        answers.add(await NoteDeletionConfigWidget.show(tester.element(playerText), 7));
    for (final answer in ['Cancel', 'Delete']) {
      unawaited(show());
      await settle(tester);
      await tester.tap(find.descendant(of: _question, matching: find.text(answer)));
      await settle(tester);
    }
    expect(answers, [false, true]);
  });
}
