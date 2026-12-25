import 'dart:async';

import 'package:anyaudiobook/_core/navigation/app_navigator.dart';
import 'package:anyaudiobook/_core/navigation/app_pages.dart';
import 'package:anyaudiobook/home/widgets/home_screen.dart';
import 'package:anyaudiobook/library/widgets/library_screen.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../helpers/back_gesture.dart';
import '../../helpers/fonts.dart';
import '../../helpers/player.dart';
import '../../helpers/sizes.dart';

Finder _labelled(String label) =>
    find.byWidgetPredicate((widget) => widget is Semantics && widget.properties.label == label);

/// Android's back gesture closes what is on top, as the back key does.
void main() {
  setUpAll(loadAppFonts);

  const android = TargetPlatformVariant({TargetPlatform.android});
  final sheet = find.byType(BottomSheet);
  final question = find.byType(AlertDialog);

  late PlayerHarness player;
  setUp(() => player = PlayerHarness());

  Future<void> openPlayer(WidgetTester tester) => player.open(tester, const Size(390, 844));

  Future<void> tap(WidgetTester tester, Finder finder) async {
    await tester.tap(finder);
    await settle(tester);
  }

  for (final (how, back) in <(String, Future<void> Function(WidgetTester))>[
    ('the gesture', swipeBack),
    (
      'the key',
      (tester) async {
        await tester.binding.handlePopRoute();
        await settle(tester);
      },
    ),
  ]) {
    group(how, () {
      testWidgets('leaves the player when nothing is over it', (tester) async {
        await openPlayer(tester);
        await back(tester);
        expect(playerText, findsNothing);
        expect(find.byType(LibraryScreen), findsOneWidget);
      }, variant: android);

      for (final (what, open) in [
        ('the contents', _labelled('Chapters and saved places')),
        ('the timer', find.text('Timer')),
        ('the voices', find.text('Nora')),
        ('the look', _labelled('Text size and theme')),
        ('a note', find.text('Note')),
      ]) {
        testWidgets('closes $what and leaves the player open', (tester) async {
          await openPlayer(tester);
          await tap(tester, open);
          expect(sheet, findsOneWidget);
          await back(tester);
          expect(sheet, findsNothing);
          expect(playerText, findsOneWidget);
          // And then the player, as ever.
          await back(tester);
          expect(playerText, findsNothing);
        }, variant: android);
      }

      testWidgets('asks before a text is given up, and closes the question', (tester) async {
        await openPlayer(tester);
        await tap(tester, find.text('Note'));
        await tester.enterText(find.byType(TextField), 'a thought');
        await tester.pump();
        await back(tester);
        expect(question, findsOneWidget);
        expect(sheet, findsOneWidget);
        await back(tester);
        expect(question, findsNothing);
        expect(find.text('a thought'), findsOneWidget);
        expect(playerText, findsOneWidget);
      }, variant: android);

      testWidgets('closes a question over the tabs, whatever a tab has open', (tester) async {
        await openPlayer(tester);
        await back(tester);
        final library = tester.element(find.byType(LibraryScreen));
        AppNavigator.push(library, const VoiceTermsPage());
        await settle(tester);
        unawaited(
          showDialog<void>(
            context: tester.element(find.byType(HomeScreen)),
            builder: (_) => const AlertDialog(title: Text('A question')),
          ),
        );
        await settle(tester);
        await back(tester);
        expect(question, findsNothing);
        expect(library.mounted, isTrue);
        expect(find.byType(LibraryScreen), findsNothing);
        await back(tester);
        expect(find.byType(LibraryScreen), findsOneWidget);
      }, variant: android);

      testWidgets('leaves the player, and not the page of the tab below it', (tester) async {
        await openPlayer(tester);
        await back(tester);
        final navigator = AppNavigator.maybeOf(tester.element(find.byType(LibraryScreen)))!
          ..show(const VoiceTermsPage());
        await settle(tester);
        AppNavigator.rootOf(tester.element(find.byType(HomeScreen)))!.show(ListeningPage(1));
        await settle(tester);
        await back(tester);
        expect(playerText, findsNothing);
        expect(navigator.state, hasLength(2));
      }, variant: android);

      testWidgets('leaves the page of the tab on screen only', (tester) async {
        await openPlayer(tester);
        await back(tester);
        final library = AppNavigator.maybeOf(tester.element(find.byType(LibraryScreen)))!
          ..show(const VoiceTermsPage());
        await settle(tester);
        await tap(tester, find.text('Voices').last);
        await back(tester);
        expect(library.state, hasLength(2));
      }, variant: android);
    });
  }

  testWidgets('a gesture that is taken back changes nothing', (tester) async {
    await openPlayer(tester);
    await tap(tester, find.text('Timer'));
    await swipeBack(tester, commit: false);
    expect(sheet, findsOneWidget);
    expect(playerText, findsOneWidget);
  }, variant: android);
}
