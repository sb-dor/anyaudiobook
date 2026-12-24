import 'dart:async';

import 'package:anyaudiobook/book_deletion/widgets/book_deletion_config_widget.dart';
import 'package:anyaudiobook/library/widgets/library_screen.dart';
import 'package:database/database.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../helpers/fake_book_deletion.dart';
import '../helpers/fake_library.dart';
import '../helpers/fonts.dart';
import '../helpers/in_view.dart';
import '../helpers/pump_app.dart';
import '../helpers/sizes.dart';

const Size _phone = Size(390, 844);

void main() {
  late FakeLibraryRepository library;
  late FakeBookDeletionRepository repository;

  setUp(() {
    library = FakeLibraryRepository([libraryBook(2), libraryBook(3, title: 'Emma')]);
    repository = FakeBookDeletionRepository(library: library);
  });

  Future<void> tap(WidgetTester tester, Finder finder) async {
    await tester.ensureVisible(finder);
    await tester.pump();
    await tester.tap(finder);
    await settle(tester);
  }

  Future<void> ask(WidgetTester tester, {String title = 'Treasure Island'}) async {
    await pumpApp(tester, library: library, deletion: repository);
    unawaited(
      BookDeletionConfigWidget.show(
        tester.element(find.byType(LibraryScreen)),
        bookId: 2,
        title: title,
      ),
    );
    await settle(tester);
  }

  const kept = 'The file you added it from stays where it is.';

  for (final (notes, places, english, russian) in const [
    (
      0,
      0,
      'The book and your place in it will be removed from the library.',
      'Книга и место, где вы остановились, будут удалены из библиотеки.',
    ),
    (
      0,
      2,
      'Your saved places in it will be deleted too.',
      'Сохранённые в ней места тоже будут удалены.',
    ),
    (1, 0, '1 note in it will be deleted too.', 'Вместе с ней будет удалена 1 заметка.'),
    (2, 0, '2 notes in it will be deleted too.', 'Вместе с ней будут удалены 2 заметки.'),
    (5, 0, '5 notes in it will be deleted too.', 'Вместе с ней будут удалены 5 заметок.'),
    (21, 0, '21 notes in it will be deleted too.', 'Вместе с ней будет удалена 21 заметка.'),
    (
      1,
      1,
      '1 note and your saved places in it will be deleted too.',
      'Вместе с ней будут удалены 1 заметка и сохранённые места.',
    ),
    (
      3,
      1,
      '3 notes and your saved places in it will be deleted too.',
      'Вместе с ней будут удалены 3 заметки и сохранённые места.',
    ),
    (
      11,
      1,
      '11 notes and your saved places in it will be deleted too.',
      'Вместе с ней будут удалены 11 заметок и сохранённые места.',
    ),
  ]) {
    for (final (locale, losses) in [('en', english), ('ru', russian)]) {
      testWidgets('with $notes notes and $places saved places says so in $locale', (tester) async {
        setWindow(tester, _phone);
        tester.platformDispatcher.localesTestValue = <Locale>[Locale(locale)];
        addTearDown(tester.platformDispatcher.clearLocalesTestValue);
        repository
          ..notes = notes
          ..savedPlaces = places;

        await ask(tester);

        final en = locale == 'en';
        expect(
          find.text(en ? 'Delete “Treasure Island”?' : 'Удалить «Treasure Island»?'),
          findsOneWidget,
        );
        expect(find.text(losses), findsOneWidget);
        expect(
          find.text(en ? kept : 'Файл, из которого вы добавили книгу, останется на месте.'),
          findsOneWidget,
        );
        if (notes == 0) {
          expect(find.textContaining(en ? 'note' : 'замет'), findsNothing);
        }
      });
    }
  }

  testWidgets('nothing is deleted when the question is cancelled', (tester) async {
    setWindow(tester, _phone);
    await ask(tester);

    await tap(tester, find.text('Cancel'));

    expect(find.byType(AlertDialog), findsNothing);
    expect(repository.deleted, isEmpty);
    expect(find.text('Treasure Island'), findsWidgets);
  });

  testWidgets('a deleted book leaves the list at once', (tester) async {
    setWindow(tester, _phone);
    await ask(tester);

    await tap(tester, find.text('Delete'));

    expect(repository.deleted, [2]);
    expect(find.byType(AlertDialog), findsNothing);
    expect(find.text('Treasure Island'), findsNothing);
    expect(find.byType(LibraryScreen), findsOneWidget);
  });

  testWidgets('a deletion that fails says so, and the book stays', (tester) async {
    setWindow(tester, _phone);
    repository.deleteFailure = const DatabaseException('SqliteException(13): full');
    await ask(tester);

    await tap(tester, find.text('Delete'));

    const failed = 'The book was not deleted: something went wrong. Try again.';
    expect(find.text(failed), findsOneWidget);
    expect(find.byType(AlertDialog), findsOneWidget);
    expect(find.text('Treasure Island'), findsWidgets);

    repository.deleteFailure = null;
    await tap(tester, find.text('Delete'));
    expect(find.byType(AlertDialog), findsNothing);
    expect(repository.deleted, [2]);
  });

  testWidgets('the question cannot be left while the deletion runs', (tester) async {
    setWindow(tester, _phone);
    repository.deleteGate = Completer<void>();
    await ask(tester);
    await tap(tester, find.text('Delete'));

    await tester.binding.handlePopRoute();
    await tester.tapAt(const Offset(5, 5));
    await settle(tester);
    expect(find.byType(AlertDialog), findsOneWidget);

    repository.deleteGate!.complete();
    await settle(tester);
    expect(find.byType(AlertDialog), findsNothing);
    expect(find.byType(LibraryScreen), findsOneWidget);
  });

  testWidgets('a count that fails offers to try again, and does not delete blind', (tester) async {
    setWindow(tester, _phone);
    repository.lossesFailure = Exception('database');
    await ask(tester);

    expect(find.text('Something went wrong'), findsOneWidget);
    expect(tester.widget<TextButton>(find.widgetWithText(TextButton, 'Delete')).onPressed, isNull);

    repository.lossesFailure = null;
    await tap(tester, find.text('Try again'));
    expect(find.text(kept), findsOneWidget);
  });

  testWidgets('everything that can be tapped is large enough and has a name', (tester) async {
    final semantics = tester.ensureSemantics();
    setWindow(tester, _phone);
    await ask(tester);

    await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
    await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
    semantics.dispose();
  });

  group('with a title of 200 characters', () {
    final title = ('Donaudampfschifffahrtsgesellschaftskapitän and the very long way home, ' * 3)
        .substring(0, 200);

    setUpAll(loadAppFonts);

    for (final size in const [Size(360, 640), Size(390, 844), Size(466, 678), Size(844, 390)]) {
      for (final scale in const [1.0, 1.5]) {
        for (final locale in languages) {
          testWidgets('what goes and why it failed stay in sight at ${size.width}x${size.height}, '
              'text $scale, $locale', (tester) async {
            final russian = locale.languageCode == 'ru';
            setLargeText(tester, size, locale);
            tester.platformDispatcher.textScaleFactorTestValue = scale;
            repository
              ..notes = 5
              ..savedPlaces = 1
              ..deleteFailure = Exception('full');
            await ask(tester, title: title);
            final notes = find.textContaining(russian ? '5 заметок' : '5 notes');

            expectInView(tester, notes);
            // As the user has it: nothing is scrolled for them.
            await tester.tap(find.text(russian ? 'Удалить' : 'Delete'));
            await settle(tester);

            expectInView(tester, notes);
            expectInView(
              tester,
              find.textContaining(russian ? 'Книга не удалена' : 'The book was not deleted'),
            );
            expectInView(tester, find.text(russian ? 'Удалить' : 'Delete'));
          });
        }
      }
    }
  });
}
