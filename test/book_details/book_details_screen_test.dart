import 'dart:async';

import 'package:anyaudiobook/_core/navigation/app_navigator.dart';
import 'package:anyaudiobook/_core/navigation/app_pages.dart';
import 'package:anyaudiobook/book_details/widgets/book_details_screen.dart';
import 'package:anyaudiobook/library/widgets/library_screen.dart';
import 'package:database/database.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../helpers/fake_book_details.dart';
import '../helpers/fake_library.dart';
import '../helpers/fonts.dart';
import '../helpers/in_view.dart';
import '../helpers/pump_app.dart';
import '../helpers/sizes.dart';

const Size _phone = Size(390, 844);

void main() {
  late FakeBookDetailsRepository repository;

  setUp(() => repository = FakeBookDetailsRepository());

  Future<void> tap(WidgetTester tester, Finder finder) async {
    await tester.ensureVisible(finder);
    await tester.pump();
    await tester.tap(finder);
    await settle(tester);
  }

  Future<void> open(WidgetTester tester) async {
    await pumpApp(tester, library: FakeLibraryRepository([libraryBook(2)]), details: repository);
    AppNavigator.rootOf(tester.element(find.byType(LibraryScreen)))!
        .change((pages) => [...pages, BookDetailsPage(2)]);
    await settle(tester);
  }

  Future<void> chooseRussian(WidgetTester tester, {String label = 'Language'}) async {
    await tap(tester, find.text(label));
    await tester.scrollUntilVisible(
      find.text('Русский'),
      200,
      scrollable: find.byType(Scrollable).last,
    );
    await tap(tester, find.text('Русский'));
  }

  FilledButton saveButton(WidgetTester tester) =>
      tester.widget<FilledButton>(find.byType(FilledButton));

  testWidgets('shows the book, with nothing to save yet', (tester) async {
    setWindow(tester, _phone);
    await open(tester);

    expect(find.text('Book details'), findsOneWidget);
    expect(find.text('Treasure Island'), findsWidgets);
    expect(find.text('R. L. Stevenson'), findsOneWidget);
    expect(find.text('English'), findsOneWidget);
    expect(find.text('2 found'), findsOneWidget);
    expect(saveButton(tester).onPressed, isNull);

    await tap(tester, find.text('Chapters'));
    expect(find.text('The Old Sea-dog'), findsOneWidget);
    expect(find.text('Black Dog'), findsOneWidget);
  });

  testWidgets('changing the language is what gets saved, and the page closes', (tester) async {
    setWindow(tester, _phone);
    await open(tester);

    await chooseRussian(tester);
    await tap(tester, find.text('Save'));

    expect(repository.saved, [
      (id: 2, title: 'Treasure Island', author: 'R. L. Stevenson', language: 'ru', voice: null),
    ]);
    expect(find.byType(BookDetailsScreen), findsNothing);
    expect(find.byType(LibraryScreen), findsOneWidget);
  });

  testWidgets('closing an unchanged book asks nothing', (tester) async {
    setWindow(tester, _phone);
    await open(tester);

    await tap(tester, find.byTooltip('Close'));

    expect(find.byType(BookDetailsScreen), findsNothing);
    expect(find.byType(AlertDialog), findsNothing);
  });

  for (final (how, leave) in <(String, Future<void> Function(WidgetTester))>[
    ('the close button', (tester) => tester.tap(find.byTooltip('Close'))),
    ('the system back', (tester) => tester.binding.handlePopRoute()),
  ]) {
    testWidgets('$how asks before losing changes', (tester) async {
      setWindow(tester, _phone);
      await open(tester);
      await chooseRussian(tester);

      await leave(tester);
      await settle(tester);
      expect(find.text('Discard the changes?'), findsOneWidget);

      await tap(tester, find.text('Keep editing'));
      expect(find.byType(BookDetailsScreen), findsOneWidget);
      expect(find.text('Русский'), findsOneWidget);

      await leave(tester);
      await settle(tester);
      await tap(tester, find.text('Discard'));
      expect(find.byType(BookDetailsScreen), findsNothing);
      expect(find.byType(LibraryScreen), findsOneWidget);
      expect(repository.saved, isEmpty);
    });
  }

  testWidgets('a change undone is not a change', (tester) async {
    setWindow(tester, _phone);
    await open(tester);

    for (final (shown, author) in [
      ('R. L. Stevenson', 'Someone'),
      ('Someone', 'R. L. Stevenson'),
    ]) {
      await tap(tester, find.text(shown));
      await tester.enterText(find.byType(TextField), author);
      await tap(tester, find.text('Save').last);
    }

    expect(saveButton(tester).onPressed, isNull);
  });

  testWidgets('a save that fails says so and keeps the edits', (tester) async {
    setWindow(tester, _phone);
    repository.saveFailure = const DatabaseException('SqliteException(13): full');
    await open(tester);
    await chooseRussian(tester);
    const notSaved = 'The changes were not saved: something went wrong. Try again.';
    expect(find.text(notSaved), findsNothing);

    await tap(tester, find.text('Save'));

    expect(find.text(notSaved), findsOneWidget);
    expect(find.text('Русский'), findsOneWidget);

    repository.saveFailure = null;
    await tap(tester, find.text('Save'));
    expect(repository.saved.single.language, 'ru');
    expect(find.byType(BookDetailsScreen), findsNothing);
  });

  testWidgets('the page cannot be left while the save runs', (tester) async {
    setWindow(tester, _phone);
    repository.saveGate = Completer<void>();
    await open(tester);
    await chooseRussian(tester);
    await tap(tester, find.text('Save'));

    await tester.binding.handlePopRoute();
    await settle(tester);
    expect(find.byType(BookDetailsScreen), findsOneWidget);
    expect(find.byType(AlertDialog), findsNothing);

    repository.saveGate!.complete();
    await settle(tester);
    expect(find.byType(BookDetailsScreen), findsNothing);
  });

  testWidgets('a load that fails offers to try again', (tester) async {
    setWindow(tester, _phone);
    repository.loadFailure = Exception('database');
    await open(tester);
    expect(find.text('Something went wrong'), findsOneWidget);

    repository.loadFailure = null;
    await tap(tester, find.text('Try again'));

    expect(find.text('Treasure Island'), findsWidgets);
    expect(find.text('Something went wrong'), findsNothing);
  });

  testWidgets('a book that is gone says so and can be left', (tester) async {
    setWindow(tester, _phone);
    repository.book = null;
    await open(tester);

    expect(find.text('This book is no longer in the library.'), findsOneWidget);

    await tap(tester, find.byTooltip('Close'));
    expect(find.byType(BookDetailsScreen), findsNothing);
  });

  testWidgets('a book deleted before the save says so, and is left without asking', (tester) async {
    setWindow(tester, _phone);
    await open(tester);
    await chooseRussian(tester);
    repository.book = null;

    await tap(tester, find.text('Save'));
    expect(find.text('This book is no longer in the library.'), findsOneWidget);

    await tap(tester, find.byTooltip('Close'));
    expect(find.byType(AlertDialog), findsNothing);
    expect(find.byType(BookDetailsScreen), findsNothing);
  });

  testWidgets('everything that can be tapped is large enough and has a name', (tester) async {
    final semantics = tester.ensureSemantics();
    setWindow(tester, _phone);
    await open(tester);
    await chooseRussian(tester);

    await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
    await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
    await tap(tester, find.byTooltip('Close'));
    await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
    semantics.dispose();
  });

  group('with a long title', () {
    setUpAll(loadAppFonts);

    for (final size in const [Size(360, 640), Size(466, 678), Size(951, 669), Size(1280, 800)]) {
      for (final locale in languages) {
        testWidgets('fits ${size.width}x${size.height} in $locale with large text', (tester) async {
          final russian = locale.languageCode == 'ru';
          setLargeText(tester, size, locale);
          repository
            ..book = bookDetails(
              title:
                  'Donaudampfschifffahrtsgesellschaftskapitän and the very long way home, told in '
                  'more words than a title should ever have',
              author: null,
            )
            ..saveFailure = Exception('full');
          await open(tester);

          await chooseRussian(tester, label: russian ? 'Язык' : 'Language');
          await tap(tester, find.text(russian ? 'Сохранить' : 'Save'));

          expectInView(
            tester,
            find.textContaining(russian ? 'Изменения не сохранены' : 'The changes were not saved'),
          );
          await tap(tester, find.byTooltip(russian ? 'Закрыть' : 'Close'));

          expect(find.byType(AlertDialog), findsOneWidget);
        });
      }
    }
  });
}
