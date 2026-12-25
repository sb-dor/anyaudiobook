import 'package:anyaudiobook/_core/navigation/app_navigator.dart';
import 'package:anyaudiobook/_core/navigation/app_pages.dart';
import 'package:anyaudiobook/library/widgets/library_screen.dart';
import 'package:anyaudiobook/listening/widgets/book_text_view.dart';
import 'package:anyaudiobook/narration/data/book_narrator.dart';
import 'package:anyaudiobook/settings/models/app_settings.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../helpers/fake_library.dart';
import '../../helpers/fake_listening.dart';
import '../../helpers/fake_saved_places.dart';
import '../../helpers/fake_voice_download.dart';
import '../../helpers/fonts.dart';
import '../../helpers/in_view.dart';
import '../../helpers/pump_app.dart';
import '../../helpers/sizes.dart';

const List<Size> _windows = <Size>[
  Size(360, 640),
  Size(390, 844),
  Size(466, 678),
  Size(640, 360),
  Size(844, 390),
  Size(600, 400),
  Size(820, 1180),
];

/// The player in every shape, in the largest text and both languages.
void main() {
  setUpAll(loadAppFonts);

  late FakeSavedPlacesRepository places;
  setUp(() => places = FakeSavedPlacesRepository());

  Future<FakeNarrator> open(
    WidgetTester tester,
    Size window,
    Locale locale, {
    double scale = 1.5,
    bool withVoices = true,
  }) async {
    setLargeText(tester, window, locale, scale: scale);
    final narrator = FakeNarrator();
    await pumpApp(
      tester,
      library: FakeLibraryRepository([libraryBook(1)]),
      settings: const AppSettings.defaults().copyWith(speed: 1.25),
      voices: FakeVoiceDownloadRepository(directory: withVoices ? '/voices' : null),
      narrator: narrator,
      savedPlaces: places,
      listening: FakeListeningRepository([
        listeningBook(
          1,
          title: 'Достопримечательности Санкт-Петербурга и его окрестностей',
          chapters: 12,
          place: 5,
          voice: 7,
        ),
      ]),
    );
    AppNavigator.rootOf(tester.element(find.byType(LibraryScreen)))!.show(ListeningPage(1));
    await settle(tester);
    return narrator;
  }

  Future<void> expectFits(WidgetTester tester) async {
    expect(tester.takeException(), isNull);
    expectWholeWords(tester);
    await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
    await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
  }

  for (final locale in languages) {
    for (final window in _windows) {
      final ru = locale.languageCode == 'ru';
      testWidgets('fits $window in $locale', (tester) async {
        final semantics = tester.ensureSemantics();
        final narrator = await open(tester, window, locale);
        await expectFits(tester);
        for (final label
            in ru
                ? [
                    'Предыдущий абзац',
                    'Предыдущее предложение',
                    'Слушать',
                    'Следующий абзац',
                    'Заметка',
                    'Сохранить место',
                    'Главы и сохранённые места',
                  ]
                : [
                    'Previous paragraph',
                    'Previous sentence',
                    'Play',
                    'Next paragraph',
                    'Note',
                    'Save place',
                    'Chapters and saved places',
                  ]) {
          expectInView(tester, find.bySemanticsLabel(label));
        }
        // Something is left for the text.
        expect(tester.getSize(find.byType(BookTextView)).height, greaterThan(130));
        expect(tester.getSize(find.byType(BookTextView)).width, greaterThan(230));

        narrator.show(5, NarrationStatus.failed);
        await settle(tester);
        await expectFits(tester);

        await tester.tap(
          find.bySemanticsLabel(ru ? 'Главы и сохранённые места' : 'Chapters and saved places'),
        );
        await settle(tester);
        await expectFits(tester);
        await tester.tap(find.text(ru ? 'Сохранённые места' : 'Saved places'));
        await settle(tester);
        // Without a place, and with one.
        await expectFits(tester);
        await places.toggle(1, 5);
        await settle(tester);
        expect(find.text('Sentence 5.'), findsOneWidget);
        await expectFits(tester);
        await tester.tap(find.byTooltip(ru ? 'Закрыть' : 'Close'));
        await settle(tester);
        // "Saved" takes its room, too.
        await expectFits(tester);

        for (final sheet in ru ? ['Таймер', 'Даниэль'] : ['Timer', 'Daniel']) {
          await tester.tap(find.text(sheet));
          await settle(tester);
          await expectFits(tester);
          await tester.tap(find.byTooltip(ru ? 'Закрыть' : 'Close'));
          await settle(tester);
        }
        await tester.tap(
          find.bySemanticsLabel(ru ? 'Размер текста и тема' : 'Text size and theme'),
        );
        await settle(tester);
        await expectFits(tester);
        semantics.dispose();
      });

      testWidgets('fits $window in $locale without the voices', (tester) async {
        final semantics = tester.ensureSemantics();
        await open(tester, window, locale, withVoices: false);
        await expectFits(tester);
        expect(tester.getSize(find.byType(BookTextView)).height, greaterThan(90));
        semantics.dispose();
      });
    }
  }
}
