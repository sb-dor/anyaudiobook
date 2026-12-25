import 'dart:async';

import 'package:anyaudiobook/narration/data/book_narrator.dart';
import 'package:anyaudiobook/narration/data/media_controls.dart';
import 'package:anyaudiobook/note_editing/widgets/note_editing_config_widget.dart';
import 'package:anyaudiobook/note_editing/widgets/note_editing_sheet.dart';
import 'package:flutter/rendering.dart' show RenderParagraph;
import 'package:flutter/services.dart' show LogicalKeyboardKey;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../helpers/fake_notes.dart';
import '../helpers/fonts.dart';
import '../helpers/in_view.dart';
import '../helpers/player.dart';
import '../helpers/pump_app.dart';
import '../helpers/sizes.dart';

const Size _phone = Size(390, 844);

final Finder _sheet = find.byType(NoteEditingSheet);
final Finder _field = find.byType(TextField);
final Finder _question = find.byType(AlertDialog);

void main() {
  setUpAll(loadAppFonts);

  late PlayerHarness player;
  setUp(() => player = PlayerHarness());

  /// The voice reads [sentence] aloud.
  Future<void> read(WidgetTester tester, int sentence) async {
    player.narrator.show(sentence, NarrationStatus.playing);
    await settle(tester);
  }

  Future<void> openNote(WidgetTester tester) async {
    await tester.tap(find.text('Note'));
    await settle(tester);
  }

  Future<void> write(WidgetTester tester, String text) async {
    await tester.enterText(_field, text);
    await tester.pump();
  }

  Finder save() => find.widgetWithText(FilledButton, 'Save note');

  bool canSave(WidgetTester tester) => tester.widget<FilledButton>(save()).enabled;

  bool reads() => player.dependencies.listeningBloc.state.data.isPlaying;

  group('the voice', () {
    testWidgets('waits while a note is written, and goes on when it is saved', (tester) async {
      await player.open(tester, _phone);
      await read(tester, 101);
      await openNote(tester);
      expect(reads(), isFalse);
      expect(find.text('New note'), findsOneWidget);
      expect(find.text('Nora waits while you write.'), findsOneWidget);
      expect(find.descendant(of: _sheet, matching: find.text('Sentence 101.')), findsOneWidget);
      await write(tester, '  a thought\n');
      await tester.tap(save());
      await settle(tester);
      expect(_sheet, findsNothing);
      expect(player.notes.saved, [(id: null, bookId: 1, sentence: 101, content: 'a thought')]);
      expect(reads(), isTrue);
    });

    testWidgets('goes on when the sheet is closed with nothing written', (tester) async {
      await player.open(tester, _phone);
      await read(tester, 101);
      await openNote(tester);
      await tester.tap(find.byTooltip('Close'));
      await settle(tester);
      expect(_sheet, findsNothing);
      expect(reads(), isTrue);
      expect(player.notes.saved, isEmpty);
    });

    testWidgets('stays paused when it was, after saving and after closing', (tester) async {
      await player.open(tester, _phone);
      await openNote(tester);
      await write(tester, 'a thought');
      await tester.tap(save());
      await settle(tester);
      expect(reads(), isFalse);
      await openNote(tester);
      await tester.tap(find.byTooltip('Close'));
      await settle(tester);
      expect(reads(), isFalse);
    });

    testWidgets('does what was asked last of the lock screen', (tester) async {
      await player.open(tester, _phone);
      await read(tester, 101);
      await openNote(tester);
      player.controls.press(MediaButton.play);
      await settle(tester);
      expect(reads(), isTrue);
      expect(find.text('Nora waits while you write.'), findsNothing);
      player.controls.press(MediaButton.pause);
      await settle(tester);
      await tester.tap(find.byTooltip('Close'));
      await settle(tester);
      expect(reads(), isFalse);
    });
  });

  group('while one sheet leaves', () {
    for (final after in const [16, 50, 100, 200, 300, 600]) {
      testWidgets('another opened after $after ms keeps the voice waiting', (tester) async {
        await player.open(tester, _phone);
        await read(tester, 101);
        await openNote(tester);
        await tester.tap(find.byTooltip('Close'));
        await tester.pump();
        await tester.pump(Duration(milliseconds: after));
        await openNote(tester);
        expect(_sheet, findsOneWidget);
        expect(reads(), isFalse);
        await tester.tap(find.byTooltip('Close'));
        await settle(tester);
        expect(reads(), isTrue);
      });
    }

    testWidgets('so does another card of the pane', (tester) async {
      player.notes.notes.addAll([bookNote(100), bookNote(102)]);
      await player.open(tester, const Size(1180, 820));
      await read(tester, 101);
      await tester.tap(find.text('A thought about 100'));
      await settle(tester);
      await tester.tap(find.byTooltip('Close'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));
      await tester.tap(find.text('A thought about 102'));
      await settle(tester);
      expect(find.descendant(of: _sheet, matching: find.text('Sentence 102.')), findsOneWidget);
      expect(reads(), isFalse);
      await tester.tap(find.byTooltip('Close'));
      await settle(tester);
      expect(reads(), isTrue);
    });

    testWidgets('leaving the page lets the voice go on', (tester) async {
      await player.open(tester, _phone);
      await read(tester, 101);
      await openNote(tester);
      await tester.tap(find.byTooltip('Close'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 50));
      await tester.binding.handlePopRoute();
      await settle(tester);
      expect(playerText, findsNothing);
      expect(reads(), isTrue);
    });
  });

  testWidgets('closed while its sentence is still read, the voice goes on', (tester) async {
    await player.open(tester, _phone);
    await read(tester, 101);
    final gate = player.notes.loadGate = Completer<void>();
    await openNote(tester);
    expect(_field, findsNothing);
    expect(reads(), isFalse);
    await tester.tap(find.byTooltip('Close'));
    await settle(tester);
    expect(_sheet, findsNothing);
    expect(reads(), isTrue);
    gate.complete();
    await settle(tester);
    expect(tester.takeException(), isNull);
  });

  testWidgets('the note is about the sentence of the moment the finger went down', (tester) async {
    await player.open(tester, _phone);
    await read(tester, 101);
    final finger = await tester.startGesture(tester.getCenter(find.text('Note')));
    await read(tester, 102);
    await finger.up();
    await settle(tester);
    // The voice reads on behind the sheet when the listener asks it to.
    await read(tester, 107);
    await write(tester, 'a thought');
    await tester.tap(save());
    await settle(tester);
    expect(player.notes.saved.single.sentence, 101);
  });

  testWidgets('a sentence that has a note opens that one', (tester) async {
    player.notes.notes.add(bookNote(101, id: 7, content: 'an old thought'));
    await player.open(tester, _phone);
    await openNote(tester);
    expect(find.text('New note'), findsNothing);
    expect(find.text('Edit note'), findsOneWidget);
    expect(find.text('an old thought'), findsOneWidget);
    await write(tester, 'a better thought');
    await tester.tap(save());
    await settle(tester);
    expect(player.notes.saved.single.id, 7);
    expect(player.notes.notes.single.content, 'a better thought');
  });

  group('Save', () {
    testWidgets('is off for nothing and for blanks', (tester) async {
      await player.open(tester, _phone);
      await openNote(tester);
      expect(canSave(tester), isFalse);
      await write(tester, ' \n\t ');
      expect(canSave(tester), isFalse);
      await write(tester, 'a');
      expect(canSave(tester), isTrue);
    });

    testWidgets('is off over 5,000 characters, and an emoji is one', (tester) async {
      await player.open(tester, _phone);
      await openNote(tester);
      const family = '👩‍👩‍👧';
      await write(tester, family * 5000);
      expect(canSave(tester), isTrue);
      expect(find.textContaining('Too long'), findsNothing);
      await write(tester, family * 5001);
      expect(canSave(tester), isFalse);
      expect(find.text('Too long: 5,001 of 5,000 characters.'), findsOneWidget);
      // What is around the text is not saved, and does not count.
      await write(tester, '  ${'a' * 5000}\n');
      expect(canSave(tester), isTrue);
      await tester.ensureVisible(save());
      await tester.tap(save());
      await settle(tester);
      expect(player.notes.saved.single.content, 'a' * 5000);
    });

    testWidgets('a text far too long is cut, so that Android can keep it', (tester) async {
      await player.open(tester, _phone);
      await openNote(tester);
      await write(tester, 'word ' * 100000);
      expect(tester.widget<TextField>(_field).controller!.text.length, lessThan(30000));
      expect(canSave(tester), isFalse);
    });

    testWidgets('so are characters made of very much, and none is torn', (tester) async {
      await player.open(tester, _phone);
      await openNote(tester);
      String text() => tester.widget<TextField>(_field).controller!.text;
      // Each is one character of 100 units.
      final heavy = 'e${'\u0301' * 99}';
      await write(tester, heavy * 3000);
      expect(text(), heavy * 500);
      // One alone that is larger than all that is allowed.
      await write(tester, 'a thought e${'\u0301' * 200000}');
      expect(text(), 'a thought ');
      expect(canSave(tester), isTrue);
    });

    testWidgets('saves once by two quick taps', (tester) async {
      final gate = player.notes.gate = Completer<void>();
      await player.open(tester, _phone);
      await openNote(tester);
      await write(tester, 'a thought');
      await tester.tap(save());
      await tester.tap(save());
      await settle(tester);
      expect(canSave(tester), isFalse);
      // It can be neither closed nor changed meanwhile.
      await tester.binding.handlePopRoute();
      await settle(tester);
      expect(_sheet, findsOneWidget);
      expect(_question, findsNothing);
      gate.complete();
      await settle(tester);
      expect(_sheet, findsNothing);
      expect(player.notes.saved, hasLength(1));
      expect(playerText, findsOneWidget);
    });

    testWidgets('that fails keeps the text and says so', (tester) async {
      player.notes.saveFailure = Exception('disk');
      await player.open(tester, _phone);
      await read(tester, 101);
      await openNote(tester);
      await write(tester, 'a thought');
      await tester.tap(save());
      await settle(tester);
      final message = find.textContaining('The note was not saved');
      expectInView(tester, message);
      expect(find.text('a thought'), findsOneWidget);
      expect(reads(), isFalse);
      player.notes.saveFailure = null;
      await tester.tap(save());
      await tester.pump();
      expect(message, findsNothing);
      await settle(tester);
      expect(_sheet, findsNothing);
      expect(reads(), isTrue);
    });
  });

  testWidgets('a sentence that could not be read can be asked for again', (tester) async {
    player.notes.loadFailure = Exception('disk');
    await player.open(tester, _phone);
    await openNote(tester);
    expect(_field, findsNothing);
    player.notes.loadFailure = null;
    await tester.tap(find.text('Try again'));
    await settle(tester);
    expect(_field, findsOneWidget);
  });

  group('closing with a text that is not saved asks first:', () {
    for (final (how, close) in <(String, Future<void> Function(WidgetTester))>[
      ('the button', (tester) => tester.tap(find.byTooltip('Close'))),
      ('back', (tester) => tester.binding.handlePopRoute()),
      ('Escape', (tester) => tester.sendKeyEvent(LogicalKeyboardKey.escape)),
      ('a tap beside it', (tester) => tester.tapAt(const Offset(20, 20))),
      (
        'a drag down',
        (tester) async {
          await tester.dragFrom(
            tester.getTopLeft(_sheet) + const Offset(100, 20),
            const Offset(0, 500),
          );
          // The sheet cannot be dragged: the button is left to close it.
          await tester.tap(find.byTooltip('Close'));
        },
      ),
    ]) {
      testWidgets(how, (tester) async {
        await player.open(tester, _phone);
        await read(tester, 101);
        await openNote(tester);
        await write(tester, 'a thought');
        await close(tester);
        await settle(tester);
        expect(find.text('Discard what you wrote?'), findsOneWidget);
        await tester.tap(find.text('Keep writing'));
        await settle(tester);
        expect(find.text('a thought'), findsOneWidget);
        expect(reads(), isFalse);

        await close(tester);
        await settle(tester);
        await tester.tap(find.text('Discard'));
        await settle(tester);
        expect(_sheet, findsNothing);
        expect(player.notes.saved, isEmpty);
        expect(reads(), isTrue);
      });

      if (how == 'a drag down') continue;
      testWidgets('$how, not without a change', (tester) async {
        player.notes.notes.add(bookNote(101, content: 'an old thought'));
        await player.open(tester, _phone);
        await openNote(tester);
        await close(tester);
        await settle(tester);
        expect(_question, findsNothing);
        expect(_sheet, findsNothing);
      });
    }
  });

  testWidgets('the text stays when the window changes its shape', (tester) async {
    await player.open(tester, const Size(466, 678));
    await openNote(tester);
    await write(tester, 'a thought');
    for (final (size, fold) in const <(Size, Rect?)>[
      (Size(951, 669), null),
      (Size(466, 678), null),
      (Size(951, 669), Rect.fromLTWH(475, 0, 0, 669)),
      (Size(411, 960), Rect.fromLTWH(0, 480, 411, 0)),
      (Size(1180, 820), null),
      (Size(844, 390), null),
      (Size(466, 678), null),
    ]) {
      setWindow(tester, size);
      tester.view.displayFeatures = [if (fold != null) halfOpenFold(fold)];
      await settle(tester);
      expect(tester.takeException(), isNull, reason: '$size');
      expect(find.text('a thought'), findsOneWidget, reason: '$size');
      if (fold != null) expectClearOf(tester, fold);
    }
    await tester.tap(save());
    await settle(tester);
    expect(player.notes.saved.single.content, 'a thought');
  });

  group('the keyboard', () {
    for (final (what, size, fold, keyboard) in const <(String, Size, Rect?, double)>[
      ('a phone', Size(390, 844), null, 336),
      ('a small phone', Size(360, 640), null, 290),
      ('a phone on its side', Size(844, 390), null, 230),
      ('a small phone on its side', Size(640, 360), null, 200),
      ('the closed foldable', Size(466, 678), null, 300),
      ('over a fold', Size(411, 960), Rect.fromLTWH(0, 480, 411, 0), 340),
      ('over a fold high in the window', Size(411, 960), Rect.fromLTWH(0, 380, 411, 0), 340),
      ('beside a fold', Size(832, 750), Rect.fromLTWH(416, 0, 0, 750), 320),
      ('beside a fold in a low window', Size(951, 669), Rect.fromLTWH(475, 0, 0, 669), 330),
      ('a tablet', Size(1180, 820), null, 400),
    ]) {
      testWidgets('on $what leaves the text and Save in reach', (tester) async {
        for (final locale in languages) {
          for (final (scale, words) in const [(1.0, 1), (1.5, 1), (1.0, 60), (1.5, 60)]) {
            final reason = '$locale $scale $words';
            player.notes.quoteOf = (sentence) => 'Sentence $sentence. ' * words;
            final ru = locale.languageCode == 'ru';
            setLargeText(tester, size, locale, scale: scale);
            await tester.pumpWidget(const SizedBox());
            tester.view.viewInsets = FakeViewPadding.zero;
            await player.open(tester, size, fold: fold == null ? null : halfOpenFold(fold));
            await tester.ensureVisible(find.text(ru ? 'Заметка' : 'Note').last);
            await tester.tap(find.text(ru ? 'Заметка' : 'Note').last);
            await settle(tester);
            tester.view.viewInsets = FakeViewPadding(bottom: keyboard);
            await settle(tester);
            await write(tester, List.generate(40, (i) => 'line $i').join('\n'));
            await settle(tester);
            expect(tester.takeException(), isNull, reason: reason);
            final free = Rect.fromLTRB(0, 0, size.width, size.height - keyboard);

            // The end of the text, where the cursor is.
            final editable = tester.state<EditableTextState>(find.byType(EditableText));
            final box = editable.renderEditable;
            final caret = box.getLocalRectForCaret(
              TextPosition(offset: editable.textEditingValue.text.length),
            );
            final cursor = MatrixUtils.transformRect(box.getTransformTo(null), caret);
            var seen = free;
            for (final clip in clipsOf(tester, box)) {
              seen = seen.intersect(clip);
            }
            expect(
              seen.inflate(1).contains(cursor.topLeft) &&
                  seen.inflate(1).contains(cursor.bottomRight),
              isTrue,
              reason: '$cursor in $seen $reason',
            );
            // More than one line of it is seen.
            final field = tester.getRect(_field).intersect(seen);
            expect(field.height, greaterThanOrEqualTo(48), reason: reason);

            final button = find.byWidgetPredicate(
              (widget) =>
                  widget is ButtonStyleButton &&
                  widget.enabled &&
                  find
                      .descendant(
                        of: find.byWidget(widget),
                        matching: find.textContaining(ru ? 'Сохранить' : 'Save'),
                      )
                      .evaluate()
                      .isNotEmpty,
            );
            expectInView(tester, button.hitTestable(), reason: reason);
            expect(tester.getRect(button).bottom, lessThanOrEqualTo(free.bottom), reason: reason);
            if (fold != null) expectClearOf(tester, fold);
            await tester.tap(button);
            await settle(tester);
            expect(_sheet, findsNothing, reason: reason);
            player.notes.notes.clear();
          }
        }
      });
    }
  });

  group('a saved note about a very long sentence opens with its own text in view', () {
    final sentence = List.filled(20, 'All emotions were abhorrent to his cold mind.').join(' ');
    for (final (what, size, fold, keyboard) in const <(String, Size, Rect?, double)>[
      ('a phone', Size(390, 844), null, 336),
      ('a small phone', Size(360, 640), null, 290),
      ('a phone on its side', Size(844, 390), null, 230),
      ('a small phone on its side', Size(640, 360), null, 200),
      ('the closed foldable', Size(466, 678), null, 300),
      ('over a fold', Size(411, 960), Rect.fromLTWH(0, 480, 411, 0), 340),
      ('beside a fold', Size(832, 750), Rect.fromLTWH(416, 0, 0, 750), 320),
      ('a tablet', Size(1180, 820), null, 400),
    ]) {
      testWidgets('on $what', (tester) async {
        for (final scale in const [1.0, 1.5]) {
          for (final lines in const [1, 40]) {
            for (final writes in const [false, true]) {
              final reason = 'scale $scale, lines $lines, ${writes ? 'to write' : 'to read'}';
              player.notes.notes
                ..clear()
                ..add(
                  bookNote(
                    101,
                    id: 7,
                    quote: sentence,
                    content: List.generate(lines, (i) => 'line $i').join('\n'),
                  ),
                );
              setLargeText(tester, size, languages.first, scale: scale);
              await tester.pumpWidget(const SizedBox());
              tester.view.viewInsets = FakeViewPadding.zero;
              await player.open(tester, size, fold: fold == null ? null : halfOpenFold(fold));
              NoteEditingConfigWidget.show(
                tester.element(playerText),
                bookId: 1,
                sentence: 101,
                id: 7,
                startsWriting: writes,
              );
              // Without the keyboard also as on a computer, which has none on the screen.
              for (final inset in writes ? <double>[0, keyboard] : const <double>[0]) {
                tester.view.viewInsets = FakeViewPadding(bottom: inset);
                await tester.pumpAndSettle(); // the field scrolls once it is there
                final box = tester
                    .state<EditableTextState>(find.byType(EditableText))
                    .renderEditable;
                var seen = Offset.zero & Size(size.width, size.height - inset);
                for (final clip in clipsOf(tester, box)) {
                  seen = seen.intersect(clip);
                }
                // The line it begins with, or the one with the cursor.
                final line = MatrixUtils.transformRect(
                  box.getTransformTo(null),
                  box.getLocalRectForCaret(
                    TextPosition(offset: writes ? box.text!.toPlainText().length : 0),
                  ),
                );
                expect(
                  seen.inflate(1).contains(line.topLeft) &&
                      seen.inflate(1).contains(line.bottomRight),
                  isTrue,
                  reason: '$line in $seen, $reason, keyboard $inset',
                );
                // Not that line alone, where there are more.
                expect(
                  tester.getRect(_field).intersect(seen).height,
                  greaterThanOrEqualTo(48),
                  reason: reason,
                );
              }
            }
          }
        }
      });
    }

    testWidgets('and a short sentence stays where it is', (tester) async {
      player.notes.notes.add(bookNote(101, id: 7));
      await player.open(tester, _phone);
      NoteEditingConfigWidget.show(
        tester.element(playerText),
        bookId: 1,
        sentence: 101,
        id: 7,
        startsWriting: false,
      );
      await settle(tester);
      expectInView(tester, find.descendant(of: _sheet, matching: find.text('Sentence 101.')));
      expectInView(tester, _field);
    });
  });

  group('a very long sentence', () {
    const quote = 'All emotions were abhorrent to his cold mind.';
    final words = List.filled(20, quote).join(' ');
    setUp(() => player.notes.quoteOf = (_) => words);

    testWidgets('leaves the text and Save in sight over the keyboard', (tester) async {
      await player.open(tester, _phone);
      await openNote(tester);
      tester.view.viewInsets = const FakeViewPadding(bottom: 336);
      await settle(tester);
      expectInView(tester, _field);
      expectInView(tester, save());
      await write(tester, 'a thought');
      await settle(tester);
      expectInView(tester, _field);
      expectInView(tester, save());
    });

    testWidgets('can be read to its end, above the text', (tester) async {
      player.notes.notes.add(bookNote(101, quote: words, content: 'an old thought'));
      await player.open(tester, _phone);
      await openNote(tester);
      final shown = find.descendant(of: _sheet, matching: find.text(words));
      expect(
        tester
            .renderObject<RenderParagraph>(
              find.descendant(of: shown, matching: find.byType(RichText)),
            )
            .didExceedMaxLines,
        isFalse,
      );
      final scroll = find.ancestor(of: shown, matching: find.byType(SingleChildScrollView));
      await tester.drag(scroll, const Offset(0, 2000));
      await settle(tester);
      expect(tester.getTopLeft(shown).dy, greaterThanOrEqualTo(tester.getTopLeft(scroll).dy));
      expect(tester.getBottomLeft(shown).dy, lessThan(tester.getTopLeft(_field).dy));
      expectInView(tester, save());
    });
  });

  group('the title', () {
    testWidgets('of a new note is told only once it is known to be new', (tester) async {
      final gate = player.notes.loadGate = Completer<void>();
      await player.open(tester, _phone);
      await openNote(tester);
      expect(find.text('New note'), findsNothing);
      expect(find.descendant(of: _sheet, matching: find.text('Note')), findsOneWidget);
      gate.complete();
      await settle(tester);
      expect(find.text('New note'), findsOneWidget);
    });

    testWidgets('of a note from a list is right from the start, and when reading fails', (
      tester,
    ) async {
      player.notes.notes.add(bookNote(101));
      final gate = player.notes.loadGate = Completer<void>();
      await player.open(tester, const Size(1180, 820));
      await tester.tap(find.text('A thought about 101'));
      await settle(tester);
      expect(find.text('Edit note'), findsOneWidget);
      player.notes.loadFailure = Exception('disk');
      gate.complete();
      await settle(tester);
      expect(find.text('Try again'), findsOneWidget);
      expect(find.text('Edit note'), findsOneWidget);
    });
  });

  testWidgets('a quote and a text from right to left stand at the right', (tester) async {
    player.notes.quoteOf = (_) => 'שלום.';
    await player.open(tester, _phone);
    await openNote(tester);
    final quote = find.text('שלום.');
    expect(Directionality.of(tester.element(quote)), TextDirection.ltr);
    expect(tester.widget<Text>(quote).textDirection, TextDirection.rtl);
    await write(tester, 'מחשבה');
    expect(tester.widget<TextField>(_field).textDirection, TextDirection.rtl);
    await write(tester, 'a thought');
    expect(tester.widget<TextField>(_field).textDirection, TextDirection.ltr);
  });

  testWidgets('Android ends the app in the background: the text comes back', (tester) async {
    await player.open(tester, _phone);
    await read(tester, 101);
    await openNote(tester);
    await write(tester, 'a thought');
    await tester.restartAndRestore();
    await settle(tester);
    expect(find.text('a thought'), findsOneWidget);
    expect(reads(), isFalse);
    expect(find.descendant(of: _sheet, matching: find.text('Sentence 101.')), findsOneWidget);
    await tester.ensureVisible(save());
    await tester.tap(save());
    await settle(tester);
    expect(player.notes.saved, [(id: null, bookId: 1, sentence: 101, content: 'a thought')]);
  });

  testWidgets('and so does a note that was being changed, with what was changed of it', (
    tester,
  ) async {
    player.notes.notes.add(bookNote(101, id: 7, content: 'an old thought'));
    await player.open(tester, _phone);
    await openNote(tester);
    await write(tester, '');
    await tester.restartAndRestore();
    await settle(tester);
    expect(_sheet, findsOneWidget);
    expect(tester.widget<TextField>(_field).controller!.text, isEmpty);
    await write(tester, 'a better thought');
    await tester.tap(save());
    await settle(tester);
    expect(player.notes.saved.single.id, 7);
  });

  testWidgets('a screen reader hears the title, the sentence, the field, and Save', (tester) async {
    final semantics = tester.ensureSemantics();
    await player.open(tester, _phone);
    await openNote(tester);
    await write(tester, 'a thought');
    expect(tester.getSemantics(find.text('New note')), isSemantics(isHeader: true));
    expect(tester.getSemantics(_field), isSemantics(isTextField: true, label: 'Your note'));
    final names = [
      for (final node in tester.semantics.simulatedAccessibilityTraversal())
        if (node.label.isNotEmpty) node.label else node.tooltip,
    ];
    expect(
      names,
      containsAllInOrder(['New note', 'Close', 'Sentence 101.', 'Your note', 'Save note']),
    );
    expect(names.where((name) => name == 'Your note'), hasLength(1));
    await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
    await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
    semantics.dispose();
  });

  group('on a Mac', () {
    const mac = TargetPlatformVariant({TargetPlatform.macOS});

    testWidgets('Space and the arrows write, and move the voice again after the sheet', (
      tester,
    ) async {
      await player.open(tester, const Size(1440, 900));
      await openNote(tester);
      await write(tester, 'a thought');
      for (final key in const [
        LogicalKeyboardKey.space,
        LogicalKeyboardKey.arrowLeft,
        LogicalKeyboardKey.arrowRight,
      ]) {
        await tester.sendKeyEvent(key);
        await settle(tester);
      }
      expect(reads(), isFalse);
      expect(player.narrator.state.sentence, 101);

      await tester.tap(save());
      await settle(tester);
      expect(_sheet, findsNothing);
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
      await settle(tester);
      expect(player.narrator.state.sentence, 102);
      await tester.sendKeyEvent(LogicalKeyboardKey.space);
      await settle(tester);
      expect(reads(), isTrue);

      // Opened with the keys resting in the field again, and left by Escape.
      await openNote(tester);
      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await settle(tester);
      expect(_sheet, findsNothing);
      expect(reads(), isTrue);
      await tester.sendKeyEvent(LogicalKeyboardKey.space);
      await settle(tester);
      expect(reads(), isFalse);
    }, variant: mac);
  });
}
