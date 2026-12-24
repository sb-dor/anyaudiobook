import 'package:anyaudiobook/_core/navigation/app_navigator.dart';
import 'package:anyaudiobook/_core/navigation/app_pages.dart';
import 'package:anyaudiobook/library/widgets/library_screen.dart';
import 'package:anyaudiobook/listening/widgets/listening_screen.dart';
import 'package:anyaudiobook/narration/data/book_narrator.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../helpers/fake_library.dart';
import '../helpers/fake_listening.dart';
import '../helpers/fake_voice_download.dart';
import '../helpers/pump_app.dart';

void main() {
  late FakeNarrator narrator;
  late FakeListeningRepository listening;
  late FakeVoiceDownloadRepository voices;

  setUp(() {
    narrator = FakeNarrator();
    listening = FakeListeningRepository([listeningBook(1, place: 5)]);
    voices = FakeVoiceDownloadRepository(directory: '/voices');
  });

  Future<void> open(WidgetTester tester, {int book = 1, bool play = false}) async {
    await pumpApp(
      tester,
      library: FakeLibraryRepository([libraryBook(1)]),
      voices: voices,
      narrator: narrator,
      listening: listening,
    );
    AppNavigator.rootOf(tester.element(find.byType(LibraryScreen)))!
        .show(ListeningPage(book, play: play));
    await tester.pumpAndSettle();
  }

  testWidgets('opens the book paused; its button plays and pauses', (tester) async {
    await open(tester);
    expect(find.text('Emma'), findsOneWidget);
    expect(narrator.state, const NarrationState(sentence: 5, status: NarrationStatus.paused));

    await tester.tap(find.text('Play'));
    await tester.pumpAndSettle();
    expect(narrator.state.status, NarrationStatus.preparing);
    await tester.tap(find.text('Pause'));
    await tester.pumpAndSettle();
    expect(narrator.state.status, NarrationStatus.paused);
    expect(find.text('Play'), findsOneWidget);
  });

  testWidgets('"Start listening" plays at once', (tester) async {
    await open(tester, play: true);
    expect(narrator.state, const NarrationState(sentence: 5, status: NarrationStatus.preparing));
    expect(listening.opened, [1]);
  });

  testWidgets('goes on reading when the page is left', (tester) async {
    await open(tester, play: true);
    await tester.tap(find.byTooltip('Back'));
    await tester.pumpAndSettle();
    expect(find.byType(ListeningScreen), findsNothing);
    expect(narrator.state.status, NarrationStatus.preparing);
  });

  testWidgets('a book that does not open can be tried again', (tester) async {
    await open(tester, book: 2);
    expect(find.text('Something went wrong'), findsOneWidget);
    listening.books[2] = listeningBook(2, title: 'Persuasion');
    await tester.tap(find.text('Play'));
    await tester.pumpAndSettle();
    expect(find.text('Something went wrong'), findsNothing);
    expect(find.text('Persuasion'), findsOneWidget);
    expect(narrator.state.status, NarrationStatus.preparing);
  });

  testWidgets('without the voices the button does nothing', (tester) async {
    voices.directory = null;
    await open(tester);
    expect(tester.widget<FilledButton>(find.byType(FilledButton)).onPressed, isNull);
  });
}
