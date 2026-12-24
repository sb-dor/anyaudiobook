import 'dart:async';

import 'package:anyaudiobook/_core/widget/language_names.dart';
import 'package:anyaudiobook/book_adding/data/book_file_picker.dart';
import 'package:anyaudiobook/book_adding/models/book_adding_progress.dart';
import 'package:anyaudiobook/book_adding/models/picked_book.dart';
import 'package:anyaudiobook/book_adding/widgets/book_adding_screen.dart';
import 'package:anyaudiobook/book_adding/widgets/book_problem_screen.dart';
import 'package:anyaudiobook/library/widgets/library_screen.dart';
import 'package:anyaudiobook/listening/widgets/listening_screen.dart';
import 'package:anyaudiobook/settings/models/app_settings.dart';
import 'package:book_reader/book_reader.dart';
import 'package:database/database.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../helpers/fake_book_adding.dart';
import '../helpers/fake_library.dart';
import '../helpers/fake_sample_player.dart';
import '../helpers/pump_app.dart';
import '../helpers/sizes.dart';

const Size _phone = Size(390, 844);

void main() {
  late FakeBookAddingRepository repository;
  late FakeBookFilePicker picker;

  setUp(() {
    repository = FakeBookAddingRepository();
    picker = FakeBookFilePicker();
  });

  Future<void> open(
    WidgetTester tester, {
    AppSettings settings = const AppSettings.defaults(),
    FakeSamplePlayer? samples,
  }) => pumpApp(tester, adding: repository, picker: picker, settings: settings, samples: samples);

  /// Chooses a file from the empty library.
  Future<void> choose(WidgetTester tester, {String label = 'Choose a file'}) async {
    await tester.ensureVisible(find.text(label));
    await tester.pump();
    await tester.tap(find.text(label));
    await settle(tester);
  }

  Future<void> tell(WidgetTester tester, BookAddingProgress progress) async {
    repository.reading!.add(progress);
    await settle(tester);
  }

  Future<void> fail(WidgetTester tester, Object error) async {
    repository.reading!.addError(error);
    await settle(tester);
  }

  Future<void> tap(WidgetTester tester, Finder finder) async {
    await tester.ensureVisible(finder);
    await tester.pump();
    await tester.tap(finder);
    await settle(tester);
  }

  /// The app with a book read and waiting to be checked.
  Future<void> ready(WidgetTester tester) async {
    setWindow(tester, _phone);
    await open(tester);
    await choose(tester);
    await tell(tester, BookAddingReady(preparedBook()));
  }

  test('every language the voices speak has a name', () {
    expect(speechLanguageNames.keys.toSet(), speechLanguages);
  });

  testWidgets('a closed picker leaves the library as it was', (tester) async {
    setWindow(tester, _phone);
    picker.file = null;
    await open(tester);

    await choose(tester);

    expect(picker.picks, 1);
    expect(find.byType(BookAddingScreen), findsNothing);
    expect(find.text('Open a book from this phone'), findsOneWidget);

    picker.file = const PickedBook(path: '/tmp/a.txt', name: 'a.txt');
    await choose(tester);
    expect(find.byType(BookAddingScreen), findsOneWidget);
  });

  testWidgets('a PDF shows the pages read, any other file only that it is read', (tester) async {
    setWindow(tester, _phone);
    await open(tester);

    await choose(tester);
    expect(find.text('Reading the book'), findsOneWidget);
    expect(find.textContaining('Page'), findsNothing);
    LinearProgressIndicator bar() => tester.widget(find.byType(LinearProgressIndicator));
    expect(bar().value, isNull);

    await tell(tester, const BookAddingReading(done: 3, total: 10));
    expect(find.text('Page 3 of 10'), findsOneWidget);
    expect(bar().value, .3);
  });

  for (final (how, leave) in <(String, Future<void> Function(WidgetTester))>[
    ('Cancel', (tester) => tester.tap(find.text('Cancel'))),
    ('the system back', (tester) => tester.binding.handlePopRoute()),
  ]) {
    testWidgets('$how ends the reading and saves nothing', (tester) async {
      setWindow(tester, _phone);
      await open(tester);
      await choose(tester);

      await leave(tester);
      await settle(tester);

      expect(find.byType(BookAddingScreen), findsNothing);
      expect(find.byType(LibraryScreen), findsOneWidget);
      expect(repository.ended, 1);
      expect(repository.saved, isEmpty);
      expect(picker.discarded, hasLength(1));
    });
  }

  /// A file that is being copied: the picker has not answered yet.
  Future<void> copying(WidgetTester tester) async {
    setWindow(tester, _phone);
    picker
      ..copies = true
      ..gate = Completer<void>();
    await open(tester);
    await choose(tester);
  }

  testWidgets('while the file is copied the reading page covers the library', (tester) async {
    await copying(tester);

    expect(find.byType(BookAddingScreen), findsOneWidget);
    expect(find.byType(LibraryScreen), findsNothing);
    expect(find.text('Reading the book'), findsOneWidget);
    expect(find.text('Cancel'), findsOneWidget);
    final bar = tester.widget<LinearProgressIndicator>(find.byType(LinearProgressIndicator));
    expect(bar.value, isNull);

    picker.gate!.complete();
    await settle(tester);
    expect(find.text('Dune.epub'), findsOneWidget);
    await tell(tester, BookAddingReady(preparedBook()));
    expect(find.text('Start listening'), findsOneWidget);
  });

  for (final (how, leave) in <(String, Future<void> Function(WidgetTester))>[
    ('Cancel', (tester) => tester.tap(find.text('Cancel'))),
    ('the system back', (tester) => tester.binding.handlePopRoute()),
  ]) {
    testWidgets('$how stops the copy, and a new pick can be made', (tester) async {
      await copying(tester);

      await leave(tester);
      await settle(tester);

      expect(picker.cancels, 1);
      expect(find.byType(BookAddingScreen), findsNothing);
      expect(find.byType(LibraryScreen), findsOneWidget);
      await choose(tester);
      expect(picker.picks, 2);
      expect(find.byType(BookAddingScreen), findsOneWidget);
    });
  }

  testWidgets('a copy that ends with nothing leaves its page', (tester) async {
    await copying(tester);

    picker.file = null;
    picker.gate!.complete();
    await settle(tester);

    expect(find.byType(BookAddingScreen), findsNothing);
    expect(find.byType(LibraryScreen), findsOneWidget);
  });

  testWidgets('no space for the copy is said, and can be tried again', (tester) async {
    await copying(tester);

    picker.failure = const BookPickException('no_space');
    picker.gate!.complete();
    await settle(tester);

    expect(find.text('Not enough space'), findsOneWidget);
    expect(
      find.text('There is not enough space on this phone for a copy of the book.'),
      findsOneWidget,
    );
    picker
      ..failure = null
      ..gate = null;
    await tap(tester, find.text('Try again'));
    expect(picker.picks, 2);
    expect(find.byType(BookAddingScreen), findsOneWidget);
  });

  testWidgets('a full disk while saving is said, and the book can be saved again', (tester) async {
    await ready(tester);
    repository.saveFailure = const DatabaseException(
      'SqliteException(13): database or disk is full',
    );

    await tap(tester, find.text('Add to library'));

    expect(
      find.text('The book was not saved: there is not enough space on this phone.'),
      findsOneWidget,
    );
    repository.saveFailure = null;
    await tap(tester, find.text('Add to library'));
    expect(repository.saved, hasLength(1));
  });

  for (final (size, device, russian) in const [
    (_phone, 'phone', 'телефоне'),
    (Size(800, 1280), 'tablet', 'планшете'),
  ]) {
    testWidgets('the words for no space name the $device, in Russian too', (tester) async {
      setWindow(tester, size);
      tester.platformDispatcher.localesTestValue = const <Locale>[Locale('ru')];
      addTearDown(tester.platformDispatcher.clearLocalesTestValue);
      picker.failure = const BookPickException('no_space');
      await open(tester);

      await choose(tester, label: 'Выбрать файл');

      expect(find.text('На этом $russian не хватает места для копии книги.'), findsOneWidget);
    });
  }

  testWidgets('the book that was read is shown to be checked', (tester) async {
    await ready(tester);

    expect(find.text('The Adventures of Sherlock Holmes'), findsWidgets);
    expect(find.text('Arthur Conan Doyle'), findsOneWidget);
    expect(find.text('English'), findsOneWidget);
    expect(find.text('2 found'), findsOneWidget);
    expect(find.text('Nora'), findsOneWidget);
    expect(find.textContaining('Something wrong?'), findsOneWidget);
  });

  testWidgets('the values of the fields stand at the right edge', (tester) async {
    await ready(tester);

    final row = find.ancestor(of: find.text('English'), matching: find.byType(InkWell)).first;
    final chevron = find.descendant(of: row, matching: find.byType(Icon));
    expect(tester.getRect(chevron).right, tester.getRect(row).right);
  });

  testWidgets('tapping Chapters lists the titles found', (tester) async {
    await ready(tester);

    await tap(tester, find.text('Chapters'));

    expect(find.text('A Scandal in Bohemia'), findsOneWidget);
    expect(find.text('The Red-Headed League'), findsOneWidget);
  });

  testWidgets('what is changed is what gets saved', (tester) async {
    await ready(tester);

    await tap(tester, find.text('Language'));
    await tester.scrollUntilVisible(
      find.text('Русский'),
      200,
      scrollable: find.byType(Scrollable).last,
    );
    await tap(tester, find.text('Русский'));
    await tap(tester, find.text('Voice'));
    await tap(tester, find.text('Vera'));
    await tap(tester, find.text('Arthur Conan Doyle'));
    await tester.enterText(find.byType(TextField), '  A. Conan Doyle ');
    await tap(tester, find.text('Save'));
    await tap(tester, find.text('The Adventures of Sherlock Holmes').last);
    await tester.enterText(find.byType(TextField), 'Sherlock');
    await tap(tester, find.text('Save'));

    await tap(tester, find.text('Add to library'));

    expect(repository.saved, [
      (title: 'Sherlock', author: 'A. Conan Doyle', language: 'ru', voice: 2),
    ]);
    expect(find.byType(BookAddingScreen), findsNothing);
    expect(find.byType(LibraryScreen), findsOneWidget);
    expect(find.byType(ListeningScreen), findsNothing);
  });

  testWidgets('an emptied title falls back, an emptied author is none', (tester) async {
    await ready(tester);

    for (final field in ['Arthur Conan Doyle', 'The Adventures of Sherlock Holmes']) {
      await tap(tester, find.text(field).last);
      await tester.enterText(find.byType(TextField), '   ');
      await tap(tester, find.text('Save'));
    }
    expect(find.text('Add an author'), findsOneWidget);

    await tap(tester, find.text('Add to library'));

    expect(repository.saved.single.title, 'The Adventures of Sherlock Holmes');
    expect(repository.saved.single.author, isNull);
  });

  testWidgets('the voice is the default one until another is chosen', (tester) async {
    setWindow(tester, _phone);
    await open(tester, settings: const AppSettings.defaults().copyWith(defaultVoice: 6));
    await choose(tester);
    await tell(tester, BookAddingReady(preparedBook()));
    expect(find.text('Theo'), findsOneWidget);

    await tap(tester, find.text('Voice'));
    await tap(tester, find.text('Nora'));
    await tap(tester, find.text('Voice'));
    await tester.scrollUntilVisible(
      find.text('Default'),
      100,
      scrollable: find.byType(Scrollable).last,
    );
    await tap(tester, find.text('Default'));
    await tap(tester, find.text('Add to library'));

    expect(repository.saved.single.voice, isNull);
  });

  testWidgets('a sample that fails says so in the sheet of the voices', (tester) async {
    setWindow(tester, _phone);
    final samples = FakeSamplePlayer()..failure = Exception('broken');
    await open(tester, samples: samples);
    await choose(tester);
    await tell(tester, BookAddingReady(preparedBook()));
    await tap(tester, find.text('Voice'));
    final message = find.text('This sample could not be played.');
    expect(message, findsNothing);

    // The last of the list: the message is in sight wherever the list has been scrolled to.
    await tap(tester, find.byTooltip('Hear Leo'));
    expect(message.hitTestable(), findsOneWidget);
    expect(find.byType(SnackBar), findsNothing);

    samples.failure = null;
    await tap(tester, find.byTooltip('Hear Max'));
    expect(message, findsNothing);
    expect(find.byTooltip('Stop Max'), findsOneWidget);
  });

  testWidgets('Start listening saves and opens the book to be played', (tester) async {
    await ready(tester);

    await tap(tester, find.text('Start listening'));

    expect(repository.saved, hasLength(1));
    expect(tester.widget<ListeningScreen>(find.byType(ListeningScreen)).bookId, 7);
    await tap(tester, find.byTooltip('Back'));
    expect(find.byType(LibraryScreen), findsOneWidget);
    expect(find.byType(BookAddingScreen), findsNothing);
  });

  testWidgets('the close button of a read book saves nothing', (tester) async {
    await ready(tester);

    await tap(tester, find.byTooltip('Cancel'));

    expect(repository.saved, isEmpty);
    expect(find.byType(BookAddingScreen), findsNothing);
  });

  testWidgets('the page cannot be left while the book is saved', (tester) async {
    await ready(tester);
    repository.saveGate = Completer<void>();

    await tap(tester, find.text('Add to library'));
    await tester.binding.handlePopRoute();
    await settle(tester);

    expect(find.byType(BookAddingScreen), findsOneWidget);
    expect(tester.widget<FilledButton>(find.byType(FilledButton)).onPressed, isNull);
    repository.saveGate!.complete();
    await settle(tester);
    expect(find.byType(BookAddingScreen), findsNothing);
  });

  testWidgets('a file added before opens the book that is there, and says so', (tester) async {
    setWindow(tester, _phone);
    await open(tester);
    await choose(tester);

    await tell(tester, const BookAddingAlreadyAdded(3));

    expect(tester.widget<ListeningScreen>(find.byType(ListeningScreen)).bookId, 3);
    expect(find.text('This book is already in your library'), findsOneWidget);
    expect(repository.saved, isEmpty);
    await tester.pumpAndSettle(const Duration(seconds: 5));
  });

  for (final (problem, heading) in const [
    (BookProblem.photosOfPages, 'This PDF is photos of pages'),
    (BookProblem.locked, 'This book is locked'),
    (BookProblem.unknownKind, 'This kind of file can’t be read yet'),
    (BookProblem.damaged, 'This file is damaged'),
    (BookProblem.noText, 'There is no text in this book'),
  ]) {
    testWidgets('a file with $problem says "$heading"', (tester) async {
      setWindow(tester, _phone);
      await open(tester);
      await choose(tester);

      await fail(tester, BookProblemException(problem));

      expect(find.text(heading), findsOneWidget);
      expect(find.text('Choose another file'), findsOneWidget);
      expect(find.byType(BookAddingScreen), findsNothing);
      await tap(tester, find.byTooltip('Close'));
      expect(find.byType(LibraryScreen), findsOneWidget);
    });
  }

  testWidgets('a problem that comes at once is shown too', (tester) async {
    setWindow(tester, _phone);
    await open(tester);

    await tester.tap(find.text('Choose a file'));
    // Told before the page of the reading is built.
    await tester.idle();
    repository.reading!.addError(const BookProblemException(BookProblem.damaged));
    await settle(tester);

    expect(find.text('This file is damaged'), findsOneWidget);
    expect(find.byType(BookAddingScreen), findsNothing);
  });

  testWidgets('Choose another file keeps the problem until a file is chosen', (tester) async {
    setWindow(tester, _phone);
    await open(tester);
    await choose(tester);
    await fail(tester, const BookProblemException(BookProblem.locked));

    picker.file = null;
    await tap(tester, find.text('Choose another file'));
    expect(find.byType(BookProblemScreen), findsOneWidget);

    picker.file = const PickedBook(path: '/tmp/b.epub', name: 'b.epub');
    await tap(tester, find.text('Choose another file'));
    expect(find.byType(BookProblemScreen), findsNothing);
    expect(find.text('b.epub'), findsOneWidget);
    expect(repository.readings, 2);
    await tap(tester, find.text('Cancel'));
    expect(find.byType(LibraryScreen), findsOneWidget);
  });

  testWidgets('a fault of the reading shows the general error', (tester) async {
    setWindow(tester, _phone);
    await open(tester);
    await choose(tester);

    await fail(tester, StateError('a bug'));

    expect(find.text('Something went wrong'), findsOneWidget);
    expect(find.text('Choose another file'), findsOneWidget);
    expect(find.byType(LinearProgressIndicator), findsNothing);
  });

  testWidgets('a picker that fails shows the general error', (tester) async {
    setWindow(tester, _phone);
    picker.failure = const BookPickException('PlatformException');
    await open(tester);

    await choose(tester);

    expect(find.text('Something went wrong'), findsOneWidget);

    picker.failure = null;
    await tap(tester, find.text('Choose another file'));
    expect(find.byType(BookAddingScreen), findsOneWidget);
  });

  testWidgets('a book that could not be saved stays, with what was changed', (tester) async {
    await ready(tester);
    await tap(tester, find.text('Arthur Conan Doyle'));
    await tester.enterText(find.byType(TextField), 'Doyle');
    await tap(tester, find.text('Save'));
    repository.saveFailure = const DatabaseException('SqliteException(10): disk I/O error');
    const notSaved = 'The book was not saved: something went wrong. Try again.';
    expect(find.text(notSaved), findsNothing);

    await tap(tester, find.text('Add to library'));

    expect(find.byType(BookAddingScreen), findsOneWidget);
    expect(find.byType(BookProblemScreen), findsNothing);
    expect(find.text(notSaved), findsOneWidget);
    expect(find.text('Doyle'), findsOneWidget);

    repository.saveFailure = null;
    await tap(tester, find.text('Add to library'));

    expect(repository.saved.single.author, 'Doyle');
    expect(find.byType(BookAddingScreen), findsNothing);
  });

  testWidgets('the fields of the book are one button each to a screen reader', (tester) async {
    final semantics = tester.ensureSemantics();
    await ready(tester);

    expect(
      tester.getSemantics(find.text('English')),
      isSemantics(label: 'Language\nEnglish', isButton: true, hasTapAction: true),
    );
    expect(
      tester.getSemantics(find.text('Arthur Conan Doyle')),
      isSemantics(label: 'Arthur Conan Doyle', hint: 'Edit', isButton: true, hasTapAction: true),
    );
    semantics.dispose();
  });

  testWidgets('everything that can be tapped is large enough and has a name', (tester) async {
    final semantics = tester.ensureSemantics();
    await ready(tester);

    await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
    await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));

    await tap(tester, find.byTooltip('Cancel'));
    await choose(tester);
    await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
    await fail(tester, const BookProblemException(BookProblem.damaged));
    await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
    await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
    semantics.dispose();
  });

  testWidgets('the library adds a book when it has some already', (tester) async {
    setWindow(tester, _phone);
    await pumpApp(
      tester,
      library: FakeLibraryRepository([libraryBook(1)]),
      adding: repository,
      picker: picker,
    );

    await tap(tester, find.byTooltip('Add a book'));

    expect(find.byType(BookAddingScreen), findsOneWidget);
  });

  for (final size in windows) {
    for (final locale in languages) {
      testWidgets('adding fits ${size.width}x${size.height} in $locale with large text', (
        tester,
      ) async {
        final russian = locale.languageCode == 'ru';
        setLargeText(tester, size, locale);
        await open(tester);
        await choose(tester, label: russian ? 'Выбрать файл' : 'Choose a file');
        await tell(tester, const BookAddingReading(done: 3, total: 10));

        await tell(
          tester,
          BookAddingReady(
            preparedBook(
              title:
                  'Donaudampfschifffahrtsgesellschaftskapitän and the very long way home, '
                  'told in more words than a title should ever have',
              author: null,
              language: 'na',
            ),
          ),
        );
        await tap(tester, find.text(russian ? 'Язык' : 'Language'));
        await tester.tapAt(const Offset(10, 10));
        await settle(tester);
        await tap(tester, find.text(russian ? 'Главы' : 'Chapters'));
        await tester.tapAt(const Offset(10, 10));
        await settle(tester);
        await tap(tester, find.text(russian ? 'Голос' : 'Voice'));
        await tester.tapAt(const Offset(10, 10));
        await settle(tester);
        await tap(tester, find.text(russian ? 'Указать автора' : 'Add an author'));
        await tap(tester, find.byType(TextButton).first);
        expect(find.byType(BookAddingScreen), findsOneWidget);
      });

      for (final problem in BookProblem.values) {
        testWidgets('$problem fits ${size.width}x${size.height} in $locale with large text', (
          tester,
        ) async {
          setLargeText(tester, size, locale);
          await open(tester);
          await choose(
            tester,
            label: locale.languageCode == 'ru' ? 'Выбрать файл' : 'Choose a file',
          );

          await fail(tester, BookProblemException(problem));

          expect(find.byType(BookProblemScreen), findsOneWidget);
        });
      }
    }
  }
}
