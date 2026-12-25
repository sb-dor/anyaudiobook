import 'package:anyaudiobook/_core/navigation/app_navigator.dart';
import 'package:anyaudiobook/_core/navigation/app_pages.dart';
import 'package:anyaudiobook/initialization/models/dependencies.dart';
import 'package:anyaudiobook/library/widgets/library_screen.dart';
import 'package:anyaudiobook/listening/widgets/book_text_view.dart';
import 'package:anyaudiobook/listening/widgets/listening_keys.dart';
import 'package:anyaudiobook/listening/widgets/play_button.dart';
import 'package:anyaudiobook/listening/widgets/player_icon.dart';
import 'package:anyaudiobook/narration/data/book_narrator.dart';
import 'package:flutter/services.dart' show LogicalKeyboardKey;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../helpers/book_text.dart';
import '../../helpers/fake_library.dart';
import '../../helpers/fake_listening.dart';
import '../../helpers/fake_voice_download.dart';
import '../../helpers/fonts.dart';
import '../../helpers/pump_app.dart';
import '../../helpers/sizes.dart';

const LogicalKeyboardKey _space = LogicalKeyboardKey.space;
const LogicalKeyboardKey _left = LogicalKeyboardKey.arrowLeft;
const LogicalKeyboardKey _right = LogicalKeyboardKey.arrowRight;

void main() {
  setUpAll(loadAppFonts);

  const mac = TargetPlatformVariant({TargetPlatform.macOS});

  late FakeNarrator narrator;
  late FakeVoiceDownloadRepository voices;
  late Dependencies dependencies;

  setUp(() {
    narrator = FakeNarrator();
    voices = FakeVoiceDownloadRepository(directory: '/voices');
  });

  AppNavigatorState navigator(WidgetTester tester) =>
      AppNavigator.rootOf(tester.element(find.byType(LibraryScreen, skipOffstage: false)))!;

  Future<void> open(WidgetTester tester, {Size window = const Size(1440, 900)}) async {
    setWindow(tester, window);
    dependencies = await pumpApp(
      tester,
      library: FakeLibraryRepository([libraryBook(1)]),
      voices: voices,
      narrator: narrator,
      listening: FakeListeningRepository([listeningBook(1, chapters: 60, place: 101)]),
    );
    navigator(tester).show(ListeningPage(1));
    await settle(tester);
  }

  Future<void> press(WidgetTester tester, LogicalKeyboardKey key, {bool shift = false}) async {
    if (shift) await tester.sendKeyDownEvent(LogicalKeyboardKey.shiftLeft);
    await tester.sendKeyEvent(key);
    if (shift) await tester.sendKeyUpEvent(LogicalKeyboardKey.shiftLeft);
    await settle(tester);
  }

  /// Whether the voice reads, or is about to.
  bool reads() => switch (narrator.state.status) {
    NarrationStatus.playing || NarrationStatus.preparing => true,
    _ => false,
  };

  testWidgets('work as soon as the page is open', (tester) async {
    await open(tester);
    await press(tester, _space);
    expect(reads(), isTrue);
    await press(tester, _space);
    expect(reads(), isFalse);
    await press(tester, _right);
    expect(narrator.state.sentence, 102);
    await press(tester, _left);
    await press(tester, _left);
    expect(narrator.state.sentence, 100);
    await press(tester, _right, shift: true);
    expect(narrator.state.sentence, 102);
    await press(tester, _left, shift: true);
    expect(narrator.state.sentence, 100);
  }, variant: mac);

  testWidgets('do nothing on a phone', (tester) async {
    await open(tester, window: const Size(390, 844));
    await press(tester, _space);
    await press(tester, _right);
    expect(reads(), isFalse);
    expect(narrator.state.sentence, 101);
  }, variant: const TargetPlatformVariant({TargetPlatform.android, TargetPlatform.iOS}));

  testWidgets('do not scroll the text', (tester) async {
    await open(tester);
    narrator.show(101, NarrationStatus.playing);
    await settle(tester);
    final before = bookTextRect(tester, 'Sentence 101.');
    await press(tester, _space);
    expect(bookTextRect(tester, 'Sentence 101.'), before);
  }, variant: mac);

  testWidgets('a held Space acts once, held arrows go on', (tester) async {
    await open(tester);
    await tester.sendKeyDownEvent(_space);
    for (var i = 0; i < 4; i++) {
      expect(await tester.sendKeyRepeatEvent(_space), isTrue, reason: 'or the Mac beeps');
    }
    await tester.sendKeyUpEvent(_space);
    await settle(tester);
    expect(reads(), isTrue);

    await tester.sendKeyDownEvent(_right);
    await tester.sendKeyRepeatEvent(_right);
    await tester.sendKeyRepeatEvent(_right);
    await tester.sendKeyUpEvent(_right);
    await settle(tester);
    expect(narrator.state.sentence, 104);
  }, variant: mac);

  testWidgets('a focused button is pressed by Space once, also when it is held', (tester) async {
    await open(tester);
    Focus.of(
      tester.element(
        find.descendant(of: find.byType(PlayButton), matching: find.byType(PlayerIcon)),
      ),
    ).requestFocus();
    await tester.pump();
    await tester.sendKeyDownEvent(_space);
    await tester.sendKeyRepeatEvent(_space);
    await tester.sendKeyRepeatEvent(_space);
    await tester.sendKeyUpEvent(_space);
    await settle(tester);
    expect(reads(), isTrue);

    // Another button than that of the voice.
    Focus.of(tester.element(find.text('Aa'))).requestFocus();
    await tester.pump();
    await press(tester, _space);
    expect(reads(), isTrue);
    expect(find.byTooltip('Close'), findsOneWidget);
  }, variant: mac);

  testWidgets('a click on a button leaves the keys as they are', (tester) async {
    await open(tester);
    await tester.tap(find.byType(PlayButton));
    await settle(tester);
    expect(reads(), isTrue);
    await press(tester, _space);
    expect(reads(), isFalse);
    await tester.tap(find.text('Speed'));
    await settle(tester);
    await press(tester, _space);
    expect(reads(), isTrue);
  }, variant: mac);

  testWidgets('rest while a sheet is open, and work again after it', (tester) async {
    await open(tester);
    await tester.tap(find.text('Timer'));
    await settle(tester);
    await press(tester, _space);
    await press(tester, _right);
    expect(reads(), isFalse);
    expect(narrator.state.sentence, 101);
    await tester.tap(find.byTooltip('Close'));
    await settle(tester);
    await press(tester, _right);
    expect(narrator.state.sentence, 102);
  }, variant: mac);

  testWidgets('work after the window has changed, also when it takes a focused button away', (
    tester,
  ) async {
    await open(tester);
    Focus.of(
      tester.element(find.descendant(of: find.byTooltip('Back'), matching: find.byType(Icon))),
    ).requestFocus();
    await tester.pump();
    for (final size in const [Size(951, 669), Size(466, 678), Size(844, 390), Size(1440, 900)]) {
      setWindow(tester, size);
      await settle(tester);
      final sentence = narrator.state.sentence;
      await press(tester, _right);
      expect(narrator.state.sentence, sentence + 1, reason: '$size');
    }
  }, variant: mac);

  testWidgets('rest under another page, and work when it is left', (tester) async {
    await open(tester);
    navigator(tester).show(const LicencesPage());
    await settle(tester);
    // Not the other way round: the arrow leads to the button Back, which Space then presses.
    await press(tester, _space);
    await press(tester, _right);
    expect(narrator.state.sentence, 101);
    expect(reads(), isFalse);
    navigator(tester).change((pages) => pages..removeLast());
    await settle(tester);
    expect(find.byType(BookTextView), findsOneWidget);
    await press(tester, _right);
    expect(narrator.state.sentence, 102);
  }, variant: mac);

  testWidgets('without the voices Space does nothing', (tester) async {
    voices.directory = null;
    await open(tester);
    await press(tester, _space);
    expect(reads(), isFalse);
  }, variant: mac);

  testWidgets('are left to a text field', (tester) async {
    await open(tester);
    final sentence = narrator.state.sentence;
    final text = TextEditingController(text: 'a note');
    addTearDown(text.dispose);
    await tester.pumpWidget(
      MaterialApp(
        home: Material(
          child: ListeningKeys(
            bloc: dependencies.listeningBloc,
            child: TextField(controller: text),
          ),
        ),
      ),
    );
    await tester.tap(find.byType(TextField));
    await tester.pump();
    text.selection = const TextSelection.collapsed(offset: 3);
    // Not handled by the app: the system then types it.
    expect(await tester.sendKeyEvent(_space), isFalse);
    expect(await tester.sendKeyDownEvent(_space), isFalse);
    expect(await tester.sendKeyRepeatEvent(_space), isFalse);
    await tester.sendKeyUpEvent(_space);
    await press(tester, _left);
    expect(text.selection.baseOffset, 2);
    await press(tester, _right, shift: true);
    expect(text.selection, const TextSelection(baseOffset: 2, extentOffset: 3));
    expect(reads(), isFalse);
    expect(narrator.state.sentence, sentence);
  }, variant: mac);
}
