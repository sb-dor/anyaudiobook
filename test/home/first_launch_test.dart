import 'package:anyaudiobook/library/widgets/library_screen.dart';
import 'package:anyaudiobook/settings/models/app_settings.dart';
import 'package:anyaudiobook/voice_download/data/voice_download_repository.dart';
import 'package:anyaudiobook/voice_download/widgets/voice_download_screen.dart';
import 'package:anyaudiobook/voices/widgets/voice_choice_screen.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../helpers/fake_preferences.dart';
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
  late FakePreferences preferences;

  setUp(() {
    preferences = FakePreferences();
    voices = FakeVoiceDownloadRepository();
    samples = FakeSamplePlayer();
  });

  Future<void> tap(WidgetTester tester, Finder finder) async {
    await tester.ensureVisible(finder);
    await tester.pump();
    await tester.tap(finder);
    await settle(tester);
  }

  /// A launch of the app: the first one, and each later one over what the earlier ones stored.
  Future<AppSettings Function()> launch(
    WidgetTester tester, {
    Size? size = _phone,
    TextScaler? textScaler,
  }) async {
    if (size != null) setWindow(tester, size);
    // Another start, not a rebuild of the same app.
    await tester.pumpWidget(const SizedBox.shrink());
    final dependencies = await pumpApp(
      tester,
      voices: voices,
      samples: samples,
      preferences: preferences,
      textScaler: textScaler,
    );
    return () => dependencies.settingsBloc.state.data;
  }

  testWidgets('the first launch asks for a voice, a later one starts in the library', (
    tester,
  ) async {
    await launch(tester);
    expect(find.byType(VoiceChoiceScreen), findsOneWidget);
    expect(find.byType(LibraryScreen), findsNothing);
    expect(find.text('Who should read to you?'), findsOneWidget);
    expect(find.text('Free. All ten come together, so you can switch later.'), findsOneWidget);

    await tap(tester, find.text('Download voices, 145\u00a0MB'));
    await launch(tester);
    expect(find.byType(VoiceChoiceScreen), findsNothing);
    expect(find.byType(LibraryScreen), findsOneWidget);
  });

  testWidgets('a voice is chosen and downloaded, then comes the library', (tester) async {
    final settings = await launch(tester);
    await tap(tester, find.text('Oscar'));
    expect(settings().defaultVoice, 5);
    expect(settings().voiceChosen, isFalse);

    await tap(tester, find.text('Download voices, 145\u00a0MB'));
    expect(settings().voiceChosen, isTrue);
    expect(voices.calls, <String>['download']);
    expect(find.text('Oscar is on the way'), findsOneWidget);

    voices.finish();
    await settleDownload(tester);
    expect(find.byType(VoiceDownloadScreen), findsNothing);
    expect(find.byType(LibraryScreen), findsOneWidget);
    expect(find.byType(VoiceChoiceScreen), findsNothing);
  });

  testWidgets('the download can be closed: the library is under it, not the choice', (
    tester,
  ) async {
    await launch(tester);
    await tap(tester, find.text('Download voices, 145\u00a0MB'));
    await tap(tester, find.byTooltip('Close'));

    expect(find.byType(LibraryScreen), findsOneWidget);
    expect(voices.listened, isTrue);
  });

  testWidgets('leaving the app in the middle loses nothing and asks nothing twice', (tester) async {
    await launch(tester);
    await tap(tester, find.text('Oscar'));

    // Closed before the download was asked for: the choice is still to be made, from Oscar.
    await launch(tester);
    expect(find.byType(VoiceChoiceScreen), findsOneWidget);
    await tap(tester, find.text('Download voices, 145\u00a0MB'));
    expect(find.text('Oscar is on the way'), findsOneWidget);

    // Closed during the download.
    voices.left = const UnfinishedDownload(done: 58000000, paused: false);
    final settings = await launch(tester);
    expect(find.byType(VoiceChoiceScreen), findsNothing);
    expect(find.byType(LibraryScreen), findsOneWidget);
    expect(settings().defaultVoice, 5);
  });

  testWidgets('voices that are there already need no download', (tester) async {
    voices.directory = '/support/voices/supertonic-3';
    await launch(tester);
    await tap(tester, find.text('Download voices, 145\u00a0MB'));

    expect(find.byType(VoiceDownloadScreen), findsNothing);
    expect(find.byType(LibraryScreen), findsOneWidget);
    expect(voices.downloads, 0);
  });

  testWidgets('the terms can be read before the download', (tester) async {
    await launch(tester);
    await tester.runAsync(() async {
      await tester.tap(
        find.textContaining('Computer-made voices. By downloading you accept their terms of use'),
      );
      await tester.pump();
      // The text comes from the files of the app.
      await Future<void>.delayed(Duration.zero);
    });
    await settle(tester);

    expect(find.text('Terms of use'), findsOneWidget);
    expect(find.textContaining('BigScience Open RAIL-M License'), findsOneWidget);
    expect(voices.downloads, 0);

    await tap(tester, find.byTooltip('Close'));
    expect(find.byType(VoiceChoiceScreen), findsOneWidget);
    expect(find.textContaining('BigScience'), findsNothing);
  });

  testWidgets('from the terms to the licences of all the app uses, and back', (tester) async {
    LicenseRegistry.reset();
    addTearDown(LicenseRegistry.reset);
    LicenseRegistry.addLicense(
      () => Stream<LicenseEntry>.value(
        const LicenseEntryWithLineBreaks(<String>['Supertonic 3'], 'Kept with the voices.'),
      ),
    );
    await launch(tester);
    await tap(tester, find.textContaining('their terms of use'));
    await tap(tester, find.text('All licences in this app'));
    await settle(tester);
    expect(find.byType(LicensePage), findsOneWidget);

    await tap(tester, find.text('Supertonic 3'));
    expect(find.text('Kept with the voices.'), findsOneWidget);
    await tester.binding.handlePopRoute();
    await settle(tester);
    expect(find.text('Supertonic 3'), findsOneWidget);
    await tester.binding.handlePopRoute();
    await settle(tester);
    expect(find.byType(LicensePage), findsNothing);
    expect(find.text('Terms of use'), findsOneWidget);
    await tester.binding.handlePopRoute();
    await settle(tester);
    expect(find.byType(VoiceChoiceScreen), findsOneWidget);
  });

  testWidgets('a sample stops when the download is asked for', (tester) async {
    await launch(tester);
    await tap(tester, find.byTooltip('Hear Nora'));
    expect(samples.playing, isTrue);

    await tap(tester, find.text('Download voices, 145\u00a0MB'));
    expect(samples.playing, isFalse);
  });

  testWidgets('the voices stand in two columns at 951x669, in one on a phone', (tester) async {
    for (final (size, columns) in const [(Size(951, 669), 2), (_phone, 1)]) {
      await launch(tester, size: size);
      final lefts = {
        for (final name in ['Nora', 'Alice', 'Vera', 'June', 'Mila', 'Oscar', 'Leo'])
          tester.getTopLeft(find.byTooltip('Hear $name')).dx,
      };
      expect(lefts, hasLength(columns), reason: '$size');
    }
  });

  group('in the fonts of the app', () {
    setUpAll(loadAppFonts);

    testWidgets('a phone keeps the title and the button in sight while the voices scroll', (
      tester,
    ) async {
      await launch(tester);
      await tester.drag(find.text('Vera'), const Offset(0, -400));
      await tester.pumpAndSettle();

      expectInView(tester, find.text('Leo'));
      expectInView(tester, find.text('Who should read to you?'));
      expectInView(tester, find.text('Download voices, 145\u00a0MB'));
    });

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
          await launch(tester, size: null);
          expect(tester.takeException(), isNull);
          final russian = locale.languageCode == 'ru';
          for (final (en, ru) in const [
            ('Who should read to you?', 'Кто будет вам читать?'),
            ('Русский', 'Русский'),
            ('Nora', 'Нора'),
            ('Leo', 'Лео'),
            ('Download voices, 145\u00a0MB', 'Скачать голоса, 145\u00a0МБ'),
          ]) {
            final text = russian ? ru : en;
            await tester.ensureVisible(find.text(text));
            await tester.pump();
            expectInView(tester, find.text(text));
          }
          final terms = find.textContaining(
            russian ? 'условия использования' : 'their terms of use',
          );
          await tester.ensureVisible(terms);
          await tester.pump();
          expect(tester.takeException(), isNull);
        });
      }
    }

    for (final locale in languages) {
      for (final (where, insets) in const [
        ('a window', FakeViewPadding.zero),
        ('a phone on its side', FakeViewPadding(left: 48, top: 24, bottom: 24)),
      ]) {
        for (final textScaler in const [null, AndroidLargeText()]) {
          testWidgets('a voice can be heard at once in $where of 640x360 in $locale'
              '${textScaler == null ? '' : ', with the text of Android'}', (tester) async {
            setLargeText(tester, const Size(640, 360), locale);
            tester.view
              ..padding = insets
              ..viewPadding = insets;
            await launch(tester, size: null, textScaler: textScaler);

            final russian = locale.languageCode == 'ru';
            expectInView(tester, find.text(russian ? 'Нора' : 'Nora'));
            expectInView(tester, find.byTooltip(russian ? 'Послушать голос: Нора' : 'Hear Nora'));
            expectInView(
              tester,
              find.text(russian ? 'Скачать голоса, 145\u00a0МБ' : 'Download voices, 145\u00a0MB'),
            );
            // The terms are not lost: they stand under the voices.
            final terms = find.textContaining(
              russian ? 'условия использования' : 'their terms of use',
            );
            await tester.ensureVisible(terms);
            await tester.pump();
            expectInView(tester, terms);
          });
        }
      }
    }

    for (final size in lowWindows) {
      for (final scale in const [1.0, 1.5]) {
        testWidgets('no Russian word is broken at $size with text $scale', (tester) async {
          setLargeText(tester, size, const Locale('ru'), scale: scale);
          await launch(tester, size: null);
          expect(tester.takeException(), isNull);
          expectWholeWords(tester);
          for (final text in ['Русский', 'Нора', 'Лео', 'Скачать голоса, 145\u00a0МБ']) {
            await tester.ensureVisible(find.text(text));
            await tester.pump();
            expectInView(tester, find.text(text));
          }
        });
      }
    }
  });
}
