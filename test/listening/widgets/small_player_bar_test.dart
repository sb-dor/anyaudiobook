import 'package:anyaudiobook/initialization/models/dependencies.dart';
import 'package:anyaudiobook/listening/bloc/listening_bloc.dart';
import 'package:anyaudiobook/listening/widgets/listening_screen.dart';
import 'package:anyaudiobook/listening/widgets/small_player_bar.dart';
import 'package:anyaudiobook/narration/data/book_narrator.dart';
import 'package:anyaudiobook/narration/data/sound_session.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../helpers/fake_library.dart';
import '../../helpers/fake_listening.dart';
import '../../helpers/fake_voice_download.dart';
import '../../helpers/fonts.dart';
import '../../helpers/in_view.dart';
import '../../helpers/pump_app.dart';
import '../../helpers/sizes.dart';

void main() {
  setUpAll(loadAppFonts);

  late FakeNarrator narrator;
  late FakeSoundSession sound;
  late Dependencies dependencies;

  Future<void> start(
    WidgetTester tester, {
    Size window = const Size(390, 844),
    String title = 'Emma',
  }) async {
    setWindow(tester, window);
    narrator = FakeNarrator();
    sound = FakeSoundSession();
    dependencies = await pumpApp(
      tester,
      library: FakeLibraryRepository([libraryBook(1)]),
      voices: FakeVoiceDownloadRepository(directory: '/voices'),
      narrator: narrator,
      sound: sound,
      listening: FakeListeningRepository([listeningBook(1, title: title)]),
    );
  }

  Future<void> listen(WidgetTester tester) async {
    dependencies.listeningBloc.add(const ListeningEvent.open(1, play: true));
    await tester.pump();
    narrator.sound();
    await settle(tester);
  }

  Future<void> show(WidgetTester tester, String tab) async {
    await tester.tap(find.text(tab).last);
    await settle(tester);
  }

  final bar = find.byKey(const ValueKey<String>('small player'));

  testWidgets('is on Notes and Voices while a book is open, not in the Library', (tester) async {
    await start(tester);
    await show(tester, 'Notes');
    expect(bar, findsNothing);
    await listen(tester);
    expect(bar, findsOneWidget);
    expect(find.descendant(of: bar, matching: find.text('Emma')), findsOneWidget);
    expect(find.text('Nora is reading'), findsOneWidget);
    await show(tester, 'Voices');
    expect(bar, findsOneWidget);
    await show(tester, 'Library');
    expect(bar, findsNothing);
  });

  for (final scale in const [1.0, 1.3, 1.5]) {
    testWidgets('is as high as it says, with text $scale', (tester) async {
      tester.platformDispatcher.textScaleFactorTestValue = scale;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      await start(tester);
      await listen(tester);
      await show(tester, 'Notes');

      final said = SmallPlayerBar.heightOf(tester.element(bar));
      final height = tester.getSize(bar).height;
      expect(height, lessThanOrEqualTo(said));
      expect(height, greaterThan(said - 6));
    });
  }

  testWidgets('pauses and plays; its words open the player', (tester) async {
    await start(tester);
    await listen(tester);
    await show(tester, 'Notes');
    await tester.tap(find.bySemanticsLabel('Pause'));
    await settle(tester);
    expect(narrator.state.status, NarrationStatus.paused);
    expect(find.text('Paused'), findsOneWidget);
    await tester.tap(find.bySemanticsLabel('Play'));
    await tester.pump();
    await tester.pump();
    expect(narrator.state.status, NarrationStatus.playing);
    narrator.sound();
    await settle(tester);

    await tester.tap(find.text('Emma'));
    await settle(tester);
    expect(find.byType(ListeningScreen), findsOneWidget);
    expect(narrator.state.status, NarrationStatus.playing);
  });

  testWidgets('does not say that the voice reads during a call', (tester) async {
    await start(tester);
    await listen(tester);
    await show(tester, 'Notes');
    sound.interrupt(SoundInterruption.began);
    await settle(tester);
    expect(find.text('Nora is reading'), findsNothing);
    expect(find.text('Paused'), findsOneWidget);
    // Its button keeps the voice from going on after the call.
    expect(find.bySemanticsLabel('Pause'), findsOneWidget);
    sound.interrupt(SoundInterruption.over);
    await tester.pump();
    narrator.sound();
    await settle(tester);
    expect(find.text('Nora is reading'), findsOneWidget);
  });

  testWidgets('goes with the voices', (tester) async {
    await start(tester);
    await listen(tester);
    await show(tester, 'Notes');
    dependencies.listeningBloc.add(const ListeningEvent.voicesChanged(null));
    await settle(tester);
    expect(bar, findsNothing);
  });

  for (final locale in languages) {
    for (final window in const [Size(360, 640), Size(466, 678), Size(640, 360), Size(1180, 820)]) {
      testWidgets('fits $window in $locale', (tester) async {
        final semantics = tester.ensureSemantics();
        await start(tester, title: 'The Adventures of Sherlock Holmes and Doctor Watson');
        setLargeText(tester, window, locale);
        await listen(tester);
        await show(tester, locale.languageCode == 'ru' ? 'Голоса' : 'Voices');
        expect(tester.takeException(), isNull);
        expectInView(tester, bar);
        expectInView(
          tester,
          find.bySemanticsLabel(locale.languageCode == 'ru' ? 'Пауза' : 'Pause'),
        );
        await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
        await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
        semantics.dispose();
      });
    }
  }
}
