import 'dart:async';

import 'package:anyaudiobook/_core/navigation/app_navigator.dart';
import 'package:anyaudiobook/_core/navigation/app_pages.dart';
import 'package:anyaudiobook/book_deletion/widgets/book_deletion_config_widget.dart';
import 'package:anyaudiobook/initialization/models/dependencies.dart';
import 'package:anyaudiobook/library/widgets/library_screen.dart';
import 'package:anyaudiobook/listening/bloc/listening_bloc.dart';
import 'package:anyaudiobook/narration/data/book_narrator.dart';
import 'package:anyaudiobook/settings/bloc/settings_bloc.dart';
import 'package:anyaudiobook/voice_download/bloc/voice_download_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../helpers/fake_book_details.dart';
import '../helpers/fake_library.dart';
import '../helpers/fake_listening.dart';
import '../helpers/fake_sample_player.dart';
import '../helpers/fake_voice_download.dart';
import '../helpers/pump_app.dart';

/// What the widgets tell the listening of what happens elsewhere in the app.
void main() {
  late FakeNarrator narrator;
  late FakeSamplePlayer samples;
  late FakeVoiceDownloadRepository voices;
  late Dependencies dependencies;

  setUp(() {
    narrator = FakeNarrator();
    samples = FakeSamplePlayer();
    voices = FakeVoiceDownloadRepository(directory: '/voices');
  });

  /// Starts the app with the book 2 being read.
  Future<void> listen(WidgetTester tester) async {
    setWindow(tester, const Size(390, 844));
    dependencies = await pumpApp(
      tester,
      library: FakeLibraryRepository([libraryBook(2), libraryBook(3)]),
      details: FakeBookDetailsRepository(bookDetails(id: 2)),
      listening: FakeListeningRepository([listeningBook(2, usesDefaultVoice: true)]),
      voices: voices,
      samples: samples,
      narrator: narrator,
    );
    dependencies.listeningBloc.add(const ListeningEvent.open(2, play: true));
    await tester.pumpAndSettle();
    narrator.sound();
    await tester.pumpAndSettle();
    expect(dependencies.listeningBloc.state.data.status, NarrationStatus.playing);
  }

  testWidgets('the voices found at the start, and removed later', (tester) async {
    await listen(tester);
    expect(narrator.voices, '/voices');
    dependencies.voiceDownloadBloc.add(const VoiceDownloadEvent.remove());
    await tester.pumpAndSettle();
    expect(narrator.voices, isNull);
    expect(narrator.state.status, NarrationStatus.paused);
  });

  testWidgets('the speed and the default voice of the settings', (tester) async {
    await listen(tester);
    dependencies.settingsBloc
      ..add(const SettingsEvent.speedChanged(1.5))
      ..add(const SettingsEvent.defaultVoiceChanged(6));
    await tester.pumpAndSettle();
    expect((narrator.speed, narrator.voice), (1.5, 6));
  });

  testWidgets('the changed details of the book', (tester) async {
    await listen(tester);
    AppNavigator.rootOf(tester.element(find.byType(LibraryScreen)))!.show(BookDetailsPage(2));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Treasure Island').last);
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'Another title');
    // First the field's, then the page's.
    for (var i = 0; i < 2; i++) {
      await tester.ensureVisible(find.text('Save').last);
      await tester.tap(find.text('Save').last);
      await tester.pumpAndSettle();
    }
    expect(dependencies.listeningBloc.state.data.book?.title, 'Another title');
    expect(dependencies.listeningBloc.state.data.book?.usesDefaultVoice, isTrue);
  });

  for (final (id, open) in [(2, false), (3, true)]) {
    testWidgets('the deletion of the book $id leaves it ${open ? 'open' : 'closed'}', (
      tester,
    ) async {
      await listen(tester);
      unawaited(
        BookDeletionConfigWidget.show(
          tester.element(find.byType(LibraryScreen)),
          bookId: id,
          title: 'Emma',
        ),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('Delete').last);
      await tester.pumpAndSettle();
      expect(dependencies.listeningBloc.state.data.book, open ? isNotNull : isNull);
      expect(narrator.state.status, open ? NarrationStatus.playing : NarrationStatus.paused);
    });
  }

  testWidgets('a sample pauses the book, and the book stops a sample', (tester) async {
    await listen(tester);
    await tester.tap(find.text('Voices').last);
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Hear June'));
    await tester.pumpAndSettle();
    expect(samples.playing, isTrue);
    expect(narrator.state.status, NarrationStatus.paused);

    // From the lock screen, for one.
    dependencies.listeningBloc.add(const ListeningEvent.play());
    await tester.pumpAndSettle();
    expect(samples.playing, isFalse);
    expect(narrator.state.status, NarrationStatus.preparing);
  });
}
