import 'dart:async';

import 'package:anyaudiobook/book_adding/data/book_file_picker.dart';
import 'package:anyaudiobook/book_adding/widgets/book_adding_screen.dart';
import 'package:anyaudiobook/settings/models/app_settings.dart';
import 'package:anyaudiobook/voice_download/data/voice_download_repository.dart';
import 'package:anyaudiobook/voice_download/models/voice_download_problem.dart';
import 'package:anyaudiobook/voice_download/widgets/voice_download_screen.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../helpers/fake_book_adding.dart';
import '../helpers/fake_voice_download.dart';
import '../helpers/fonts.dart';
import '../helpers/in_view.dart';
import '../helpers/pump_app.dart';
import '../helpers/sizes.dart';

const Size _phone = Size(390, 844);

void main() {
  late FakeVoiceDownloadRepository voices;
  late FakeBookFilePicker picker;

  setUp(() {
    voices = FakeVoiceDownloadRepository();
    picker = FakeBookFilePicker();
  });

  Future<void> tap(WidgetTester tester, Finder finder) async {
    await tester.ensureVisible(finder);
    await tester.pump();
    await tester.tap(finder);
    await settle(tester);
  }

  /// Opens the Voices tab.
  Future<void> openTab(
    WidgetTester tester, {
    Size? size = _phone,
    AppSettings settings = const AppSettings.defaults(),
    bool russian = false,
  }) async {
    if (size != null) setWindow(tester, size);
    await pumpApp(tester, voices: voices, picker: picker, settings: settings);
    await tap(tester, find.text(russian ? 'Голоса' : 'Voices').last);
  }

  /// Opens the download from the Voices tab.
  Future<void> open(
    WidgetTester tester, {
    AppSettings settings = const AppSettings.defaults(),
  }) async {
    await openTab(tester, settings: settings);
    await tap(tester, find.text('Download voices, 145\u00a0MB'));
  }

  Future<void> arrive(WidgetTester tester, int done) async {
    voices.arrival!.add(done);
    await settle(tester);
  }

  testWidgets('the screen counts the megabytes of the chosen voice', (tester) async {
    await open(tester, settings: const AppSettings.defaults().copyWith(defaultVoice: 5));
    expect(find.text('Oscar is on the way'), findsOneWidget);
    expect(find.text('0 of 145\u00a0MB'), findsOneWidget);

    await arrive(tester, 58999999);
    expect(find.text('58 of 145\u00a0MB'), findsOneWidget);
    final bar = tester.widget<LinearProgressIndicator>(find.byType(LinearProgressIndicator));
    expect(bar.value, moreOrLessEquals(.406, epsilon: .001));
    expect(find.bySemanticsLabel('40 percent downloaded'), findsOneWidget);
  });

  testWidgets('Pause and Resume take turns and keep the count', (tester) async {
    await open(tester);
    await arrive(tester, 58000000);

    await tap(tester, find.text('Pause'));
    await settleDownload(tester);
    expect(find.text('Pause'), findsNothing);
    expect(find.text('58 of 145\u00a0MB'), findsOneWidget);

    await tap(tester, find.text('Resume'));
    expect(find.text('Pause'), findsOneWidget);
    expect(find.text('58 of 145\u00a0MB'), findsOneWidget);
    expect(voices.calls, <String>['download', 'pause', 'download']);
  });

  testWidgets('a book can be added while the voices arrive', (tester) async {
    await open(tester);
    expect(find.text('You can pick a book while you wait.'), findsOneWidget);

    await tap(tester, find.text('Add a book'));

    expect(picker.picks, 1);
    expect(find.byType(BookAddingScreen), findsOneWidget);
    expect(voices.listened, isTrue);
  });

  testWidgets('the screen closes once the voices are there', (tester) async {
    await open(tester);
    voices.finish();
    await settleDownload(tester);

    expect(find.byType(VoiceDownloadScreen), findsNothing);
    expect(find.text('Download voices, 145\u00a0MB'), findsNothing);
  });

  testWidgets('the end of the download leaves the book that is being added', (tester) async {
    await open(tester);
    await tap(tester, find.text('Add a book'));
    voices.finish();
    await settleDownload(tester);
    expect(find.byType(BookAddingScreen), findsOneWidget);

    await tap(tester, find.text('Cancel'));
    expect(find.byType(BookAddingScreen), findsNothing);
    expect(find.byType(VoiceDownloadScreen), findsNothing);
  });

  for (final chosen in <bool>[true, false]) {
    testWidgets('the end of the download while the picker is up, ${chosen ? 'then a' : 'and no'} '
        'file is chosen', (tester) async {
      picker.gate = Completer<void>();
      if (!chosen) picker.file = null;
      await open(tester);
      await tap(tester, find.text('Add a book'));
      voices.finish();
      await settleDownload(tester);
      expect(find.byType(VoiceDownloadScreen), findsNothing);

      picker.gate!.complete();
      await settle(tester);
      expect(find.byType(BookAddingScreen), chosen ? findsOneWidget : findsNothing);
      expect(picker.discarded, isEmpty);
    });
  }

  testWidgets('a picker that fails after the end of the download is still told', (tester) async {
    picker
      ..gate = Completer<void>()
      ..failure = const BookPickException('no_space');
    await open(tester);
    await tap(tester, find.text('Add a book'));
    voices.finish();
    await settleDownload(tester);

    picker.gate!.complete();
    await settle(tester);
    expect(find.text('Not enough space'), findsOneWidget);
  });

  testWidgets('a start-up check that finds the voices closes the screen too', (tester) async {
    voices
      ..directory = '/support/voices/supertonic-3'
      ..checkGate = Completer<void>();
    await open(tester);
    expect(find.byType(VoiceDownloadScreen), findsOneWidget);

    voices.checkGate!.complete();
    await settle(tester);
    expect(find.byType(VoiceDownloadScreen), findsNothing);
    expect(voices.downloads, 0);
  });

  testWidgets('leaving the screen does not stop the download, and the tab leads back to it', (
    tester,
  ) async {
    await open(tester);
    await arrive(tester, 58000000);
    await tap(tester, find.byTooltip('Close'));
    expect(find.byType(VoiceDownloadScreen), findsNothing);

    await tap(tester, find.text('Show download'));
    expect(find.text('58 of 145\u00a0MB'), findsOneWidget);
    expect(voices.calls, <String>['download']);
  });

  testWidgets('a download paused in an earlier run is shown as paused', (tester) async {
    voices.left = const UnfinishedDownload(done: 58000000, paused: true);
    await openTab(tester);
    await tap(tester, find.text('Show download'));
    expect(find.text('58 of 145\u00a0MB'), findsOneWidget);
    expect(find.text('Resume'), findsOneWidget);
    expect(voices.downloads, 0);
  });

  for (final (problem, title, text) in <(VoiceDownloadProblem, String, String)>[
    (
      VoiceDownloadProblem.noSpace,
      'Not enough space',
      'The voices need 145\u00a0MB. Free up some space on this phone, then try again. '
          'What has already arrived is kept.',
    ),
    (
      VoiceDownloadProblem.noConnection,
      'The download has stopped',
      'Check the internet connection, then try again. What has already arrived is kept.',
    ),
    (
      VoiceDownloadProblem.damaged,
      'The voices arrived damaged',
      'A part of them came through wrong twice. Try again: only that part is downloaded anew.',
    ),
    (
      VoiceDownloadProblem.other,
      'The download has stopped',
      'Something went wrong. Try again. What has already arrived is kept.',
    ),
  ]) {
    testWidgets('$problem is told in words and can be tried again', (tester) async {
      debugDefaultTargetPlatformOverride = TargetPlatform.android;
      await open(tester);
      voices.fail(VoiceDownloadException(problem));
      await settleDownload(tester);

      expect(find.text(title), findsOneWidget);
      expect(find.text(text), findsOneWidget);
      expect(find.text('Pause'), findsNothing);

      await tap(tester, find.text('Try again'));
      expect(voices.downloads, 2);
      expect(find.text('0 of 145\u00a0MB'), findsOneWidget);
      debugDefaultTargetPlatformOverride = null;
    });
  }

  for (final size in windows) {
    for (final locale in languages) {
      testWidgets('everything is in reach at $size in $locale with large text', (tester) async {
        await loadAppFonts();
        setLargeText(tester, size, locale);
        await openTab(tester, size: null, russian: locale.languageCode == 'ru');
        await tap(
          tester,
          find.text(
            locale.languageCode == 'ru'
                ? 'Скачать голоса, 145\u00a0МБ'
                : 'Download voices, 145\u00a0MB',
          ),
        );
        await arrive(tester, 58000000);
        expect(tester.takeException(), isNull);
        final add = find.text(locale.languageCode == 'ru' ? 'Добавить книгу' : 'Add a book');
        await tester.ensureVisible(add);
        await tester.pump();
        expectInView(tester, add);

        for (final problem in VoiceDownloadProblem.values) {
          voices.fail(VoiceDownloadException(problem));
          await settleDownload(tester);
          expect(tester.takeException(), isNull);
          await tap(tester, find.text(locale.languageCode == 'ru' ? 'Повторить' : 'Try again'));
        }
      });
    }
  }
}
