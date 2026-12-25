import 'dart:ui' show DisplayFeature, DisplayFeatureState, DisplayFeatureType, Tristate;

import 'package:anyaudiobook/settings/models/app_settings.dart';
import 'package:anyaudiobook/voice_download/data/voice_download_repository.dart';
import 'package:anyaudiobook/voice_download/models/voice_download_problem.dart';
import 'package:anyaudiobook/voice_download/widgets/voice_download_screen.dart';
import 'package:anyaudiobook/voices/widgets/voices_screen.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../helpers/fake_library.dart';
import '../helpers/fake_sample_player.dart';
import '../helpers/fake_voice_download.dart';
import '../helpers/fonts.dart';
import '../helpers/in_view.dart';
import '../helpers/pump_app.dart';
import '../helpers/sizes.dart';

const Size _phone = Size(390, 844);

void main() {
  late FakeVoiceDownloadRepository voices;
  late FakeSamplePlayer samples;

  setUp(() {
    voices = FakeVoiceDownloadRepository(directory: '/support/voices/supertonic-3');
    samples = FakeSamplePlayer();
  });

  Future<void> tap(WidgetTester tester, Finder finder) async {
    await tester.ensureVisible(finder);
    await tester.pump();
    await tester.tap(finder);
    await settle(tester);
  }

  /// Opens the Voices tab.
  Future<AppSettings Function()> open(
    WidgetTester tester, {
    Size? size = _phone,
    int defaultVoice = 0,
    bool russian = false,
  }) async {
    if (size != null) setWindow(tester, size);
    final dependencies = await pumpApp(
      tester,
      voices: voices,
      samples: samples,
      settings: const AppSettings.defaults().copyWith(defaultVoice: defaultVoice),
      library: FakeLibraryRepository([libraryBook(1)]),
    );
    await tap(tester, find.text(russian ? 'Голоса' : 'Voices').last);
    return () => dependencies.settingsBloc.state.data;
  }

  testWidgets('the default voice is marked, and another one can be made the default', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    final settings = await open(tester, defaultVoice: 3);
    bool selected(String name) =>
        tester.getSemantics(find.text(name)).flagsCollection.isSelected == Tristate.isTrue;
    expect(selected('June'), isTrue);
    expect(selected('Nora'), isFalse);

    await tap(tester, find.text('Nora'));
    expect(settings().defaultVoice, 0);
    expect(selected('Nora'), isTrue);
    expect(selected('June'), isFalse);
    semantics.dispose();
  });

  testWidgets('Remove asks first, and leaves the books and the sample that plays', (tester) async {
    await open(tester);
    expect(find.text('Voices use 145\u00a0MB'), findsOneWidget);
    await tap(tester, find.byTooltip('Hear June'));

    await tap(tester, find.text('Remove'));
    expect(find.text('Remove the voices?'), findsOneWidget);
    expect(find.textContaining('Your books and notes stay.'), findsOneWidget);
    expect(voices.calls, isEmpty);
    await tap(tester, find.text('Cancel'));
    expect(voices.calls, isEmpty);
    expect(find.text('Voices use 145\u00a0MB'), findsOneWidget);

    await tap(tester, find.text('Remove'));
    await tap(tester, find.text('Remove').last);
    await settleDownload(tester);
    expect(voices.calls, ['remove']);
    expect(find.text('Voices use 145\u00a0MB'), findsNothing);
    expect(find.text('Download voices, 145\u00a0MB'), findsOneWidget);
    // The samples belong to the app, not to what was removed.
    expect(samples.playing, isTrue);

    await tap(tester, find.text('Library').last);
    expect(find.text(libraryBook(1).title), findsOneWidget);
  });

  testWidgets('voices that could not be removed are still there, and it is said', (tester) async {
    await open(tester);
    voices.failure = Exception('locked');
    await tap(tester, find.text('Remove'));
    await tap(tester, find.text('Remove').last);
    await settleDownload(tester);

    expect(
      find.text('The voices were not removed: something went wrong. Try again.'),
      findsOneWidget,
    );
    expect(find.text('Voices use 145\u00a0MB'), findsOneWidget);
  });

  testWidgets('the terms can be read here also when the voices are there', (tester) async {
    await open(tester);
    expect(find.textContaining('By downloading'), findsNothing);
    final line = find.text('Computer-made voices. Their terms of use');
    expect(
      tester.getTopLeft(line).dy,
      greaterThan(tester.getBottomLeft(find.text('Leo')).dy),
      reason: 'at the end of the list',
    );
    expect(
      tester.getSize(find.ancestor(of: line, matching: find.byType(InkWell)).first).height,
      48,
    );
    await tap(tester, line);
    expect(find.text('Terms of use'), findsOneWidget);

    await tap(tester, find.text('All licences in this app'));
    expect(find.byType(LicensePage), findsOneWidget);
  });

  testWidgets('a sample that fails says so', (tester) async {
    samples.failure = Exception('broken');
    await open(tester);
    await tap(tester, find.byTooltip('Hear June'));
    expect(find.widgetWithText(SnackBar, 'This sample could not be played.'), findsOneWidget);
  });

  testWidgets('missing voices are offered here, with their terms', (tester) async {
    voices.directory = null;
    await open(tester);
    expect(find.textContaining('By downloading you accept their terms of use'), findsOneWidget);
    expect(find.textContaining('Their terms of use'), findsNothing);
    expect(find.text('Remove'), findsNothing);

    await tap(tester, find.text('Download voices, 145\u00a0MB'));
    expect(voices.calls, ['download']);
    expect(find.byType(VoiceDownloadScreen), findsOneWidget);

    voices.finish();
    await settleDownload(tester);
    expect(find.byType(VoicesScreen), findsOneWidget);
    expect(find.text('Voices use 145\u00a0MB'), findsOneWidget);
  });

  for (final (paused, text) in const [
    (false, 'Downloading: 58 of 145\u00a0MB'),
    (true, 'Paused: 58 of 145\u00a0MB'),
  ]) {
    testWidgets('a download is told and leads to its screen, ${paused ? 'paused' : 'running'}', (
      tester,
    ) async {
      voices
        ..directory = null
        ..left = UnfinishedDownload(done: 58000000, paused: paused);
      await open(tester);
      expect(find.text(text), findsOneWidget);
      expect(find.text('Download voices, 145\u00a0MB'), findsNothing);

      final calls = List.of(voices.calls);
      await tap(tester, find.text('Show download'));
      expect(find.byType(VoiceDownloadScreen), findsOneWidget);
      expect(voices.calls, calls, reason: 'only looked at');
    });
  }

  testWidgets('a download that has stopped leads to what is the matter', (tester) async {
    voices
      ..directory = null
      ..left = const UnfinishedDownload(done: 58000000, paused: false);
    await open(tester);
    voices.fail(const VoiceDownloadException(VoiceDownloadProblem.noSpace));
    await settleDownload(tester);
    expect(find.text('The download has stopped'), findsOneWidget);

    await tap(tester, find.text('Show download'));
    expect(find.text('Not enough space'), findsOneWidget);
  });

  testWidgets('a sample stops when another tab is opened, or a page over this one', (tester) async {
    voices.directory = null;
    await open(tester);
    await tap(tester, find.byTooltip('Hear June'));
    expect(samples.playing, isTrue);
    await tap(tester, find.text('Notes'));
    expect(samples.playing, isFalse);

    await tap(tester, find.text('Voices').last);
    expect(find.byTooltip('Hear June'), findsOneWidget);
    await tap(tester, find.byTooltip('Hear June'));
    await tap(tester, find.text('Download voices, 145\u00a0MB'));
    expect(samples.playing, isFalse);
  });

  testWidgets('the open Duo has the sample at the left and the voices at the right', (
    tester,
  ) async {
    await open(tester, size: const Size(951, 669));
    const half = 951 / 2;
    for (final text in [
      'Hello, I’m Nora. Shall we open a book?',
      'Voices use 145\u00a0MB',
      'Remove',
    ]) {
      expect(tester.getRect(find.text(text)).right, lessThan(half), reason: text);
    }
    for (final name in ['Nora', 'June', 'Leo']) {
      expect(tester.getRect(find.byTooltip('Hear $name')).left, greaterThan(half), reason: name);
    }
  });

  testWidgets('nothing crosses a fold that runs down', (tester) async {
    tester.view.displayFeatures = const [
      DisplayFeature(
        bounds: Rect.fromLTWH(380, 0, 40, 900),
        type: DisplayFeatureType.hinge,
        state: DisplayFeatureState.postureFlat,
      ),
    ];
    await open(tester, size: const Size(800, 900));
    expect(
      tester.getRect(find.text('Hello, I’m Nora. Shall we open a book?')).right,
      lessThanOrEqualTo(380),
    );
    expect(tester.getRect(find.text('Remove')).right, lessThanOrEqualTo(380));
    expect(tester.getRect(find.byTooltip('Hear Nora')).left, greaterThanOrEqualTo(420));
  });

  group('in the fonts of the app', () {
    setUpAll(loadAppFonts);

    for (final size in const [
      ...windows,
      Size(320, 568),
      Size(466, 678),
      Size(844, 390),
      Size(360, 320),
      Size(820, 1180),
    ]) {
      for (final locale in languages) {
        testWidgets('everything is in reach at $size in $locale with large text', (tester) async {
          setLargeText(tester, size, locale);
          final russian = locale.languageCode == 'ru';
          await open(tester, size: null, russian: russian);
          expect(tester.takeException(), isNull);
          Future<void> reach(String text) async {
            await tester.ensureVisible(find.text(text));
            await tester.pump();
            expectInView(tester, find.text(text));
            expect(tester.takeException(), isNull);
          }

          await reach('Русский');
          await reach(russian ? 'Лео' : 'Leo');
          await reach(russian ? 'Голоса занимают 145\u00a0МБ' : 'Voices use 145\u00a0MB');
          await reach(russian ? 'Удалить' : 'Remove');

          await tap(tester, find.text(russian ? 'Удалить' : 'Remove'));
          expect(tester.takeException(), isNull);
          await tap(tester, find.text(russian ? 'Удалить' : 'Remove').last);
          await settleDownload(tester);
          await reach(russian ? 'Скачать голоса, 145\u00a0МБ' : 'Download voices, 145\u00a0MB');
        });
      }
    }

    for (final size in lowWindows) {
      for (final scale in const [1.0, 1.5]) {
        testWidgets('no Russian word is broken at $size with text $scale', (tester) async {
          setLargeText(tester, size, const Locale('ru'), scale: scale);
          await open(tester, size: null, russian: true);
          expect(tester.takeException(), isNull);
          expectWholeWords(tester);
          for (final text in [
            'Русский',
            'Нора',
            'Лео',
            'Голоса созданы компьютером. Условия использования',
            'Удалить',
          ]) {
            await tester.ensureVisible(find.text(text));
            await tester.pump();
            expectInView(tester, find.text(text));
          }
        });
      }
    }
  });
}
