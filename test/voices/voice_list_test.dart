import 'dart:async';

import 'package:anyaudiobook/_core/localization/localization.dart';
import 'package:anyaudiobook/initialization/models/dependencies.dart';
import 'package:anyaudiobook/voices/widgets/voice_list.dart';
import 'package:anyaudiobook/voices/widgets/voice_sample.dart';
import 'package:anyaudiobook/voices/widgets/voice_sample_config_widget.dart';
import 'package:cupertino_ui/cupertino_ui.dart' show GlobalCupertinoLocalizations;
import 'package:flutter_localizations/flutter_localizations.dart' show GlobalWidgetsLocalizations;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ui/ui.dart' show AppColors, AppThemeData;

import '../helpers/fake_listening.dart';
import '../helpers/fake_sample_player.dart';
import '../helpers/pump_app.dart';

void main() {
  late FakeSamplePlayer samples;
  late List<int> chosen;

  setUp(() {
    samples = FakeSamplePlayer();
    chosen = <int>[];
  });

  /// The list alone, as another screen may use it, with the sentence and the switch above it.
  Future<void> pumpList(WidgetTester tester, {Locale locale = const Locale('en')}) async {
    setWindow(tester, const Size(390, 1200));
    final listeningBloc = fakeListeningBloc();
    addTearDown(() => unawaited(listeningBloc.close()));
    final dependencies = Dependencies()
      ..samplePlayer = samples
      ..listeningBloc = listeningBloc;
    await tester.pumpWidget(
      dependencies.inject(
        child: MaterialApp(
          locale: locale,
          localizationsDelegates: const [
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
            Localization.delegate,
          ],
          supportedLocales: Localization.supportedLocales,
          theme: AppThemeData.light(),
          home: Scaffold(
            body: VoiceSampleConfigWidget(
              child: SingleChildScrollView(
                child: Column(
                  children: <Widget>[
                    const VoiceSampleSentence(selected: 5, fontSize: 21),
                    const VoiceSampleLanguage(),
                    VoiceList(selected: 5, onSelected: chosen.add),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  Future<void> tap(WidgetTester tester, Finder finder) async {
    await tester.tap(finder);
    await tester.pumpAndSettle();
  }

  Color? dot(WidgetTester tester, String tooltip) => tester
      .widget<IconButton>(
        find.ancestor(of: find.byTooltip(tooltip), matching: find.byType(IconButton)).first,
      )
      .style
      ?.backgroundColor
      ?.resolve(const <WidgetState>{});

  testWidgets('one sample is heard at a time, and a second tap stops it', (tester) async {
    await pumpList(tester);
    await tap(tester, find.byTooltip('Hear June'));
    expect(samples.calls, ['3_en']);
    expect(find.byTooltip('Stop June'), findsOneWidget);

    await tap(tester, find.byTooltip('Hear Nora'));
    expect(samples.calls, ['3_en', '0_en']);
    expect(find.byTooltip('Hear June'), findsOneWidget);
    expect(find.byTooltip('Stop Nora'), findsOneWidget);

    await tap(tester, find.byTooltip('Stop Nora'));
    expect(samples.calls.last, 'stop');
    expect(find.byTooltip('Hear Nora'), findsOneWidget);
    expect(chosen, isEmpty);
  });

  testWidgets('a sample that ends is no longer marked', (tester) async {
    await pumpList(tester);
    await tap(tester, find.byTooltip('Hear June'));
    samples.end();
    await tester.pumpAndSettle();
    expect(find.byTooltip('Hear June'), findsOneWidget);
  });

  testWidgets('the switch to Русский plays the Russian samples', (tester) async {
    await pumpList(tester);
    expect(find.text('Hello, I’m Oscar. Shall we open a book?'), findsOneWidget);
    await tap(tester, find.text('Русский'));
    expect(samples.calls, isEmpty);
    expect(find.text('Привет, я Оскар. Откроем книгу?'), findsOneWidget);

    await tap(tester, find.byTooltip('Hear June'));
    expect(samples.calls, ['3_ru']);
    expect(find.text('Привет, я Джун. Откроем книгу?'), findsOneWidget);

    await tap(tester, find.text('English'));
    expect(samples.calls, ['3_ru', '3_en']);
  });

  testWidgets('the samples start in the language of the app', (tester) async {
    await pumpList(tester, locale: const Locale('ru'));
    await tap(tester, find.byTooltip('Послушать голос: Джун'));
    expect(samples.calls, ['3_ru']);
  });

  testWidgets('the sample that plays is the only yellow', (tester) async {
    await pumpList(tester);
    TextStyle? sentence(String text) => tester.widget<Text>(find.text(text)).textSpan?.style;
    const oscar = 'Hello, I’m Oscar. Shall we open a book?';
    expect(sentence(oscar)?.backgroundColor, isNull);
    expect(dot(tester, 'Hear Oscar'), AppColors.light.background);

    await tap(tester, find.byTooltip('Hear June'));
    expect(
      sentence('Hello, I’m June. Shall we open a book?')?.backgroundColor,
      AppColors.light.spokenBackground,
    );
    expect(dot(tester, 'Stop June'), AppColors.light.voice);
    // The chosen voice is marked otherwise.
    expect(dot(tester, 'Hear Oscar'), AppColors.light.background);
  });

  testWidgets('a sample that fails is not marked', (tester) async {
    samples.failure = Exception('broken');
    await pumpList(tester);
    await tap(tester, find.byTooltip('Hear June'));
    expect(find.byTooltip('Hear June'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('a sample stops when the app goes to the background and when the list goes', (
    tester,
  ) async {
    addTearDown(() => tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed));
    await pumpList(tester);
    await tap(tester, find.byTooltip('Hear June'));
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
    await tester.pump();
    expect(samples.playing, isTrue, reason: 'still in sight');
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.hidden);
    await tester.pump();
    expect(samples.playing, isFalse);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await tester.pumpAndSettle();
    expect(samples.playing, isFalse);

    await tap(tester, find.byTooltip('Hear June'));
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump();
    expect(samples.playing, isFalse);
  });

  testWidgets('a tap on a voice chooses it', (tester) async {
    await pumpList(tester);
    await tap(tester, find.text('Vera'));
    expect(chosen, [2]);
    expect(samples.calls, isEmpty);
  });

  for (final (locale, hear, name, kind) in const [
    ('en', 'Hear Oscar', 'Oscar', 'Male'),
    ('ru', 'Послушать голос: Оскар', 'Оскар', 'Мужской'),
  ]) {
    testWidgets('a screen reader is told all, and all is large enough to touch, $locale', (
      tester,
    ) async {
      final semantics = tester.ensureSemantics();
      await pumpList(tester, locale: Locale(locale));
      expect(
        tester.getSemantics(find.text(name)),
        isSemantics(label: '$name\n$kind', isButton: true, isSelected: true, hasTapAction: true),
      );
      expect(
        tester.getSemantics(find.text(locale == 'ru' ? 'Вера' : 'Vera')),
        isSemantics(isButton: true, isSelected: false),
      );
      expect(
        tester.getSemantics(find.byTooltip(hear)),
        isSemantics(tooltip: hear, isButton: true, hasTapAction: true),
      );
      expect(
        find.bySemanticsLabel(locale == 'ru' ? 'Язык примеров' : 'Language of the samples'),
        findsOneWidget,
      );
      await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
      await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
      semantics.dispose();
    });
  }
}
