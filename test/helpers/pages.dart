import 'dart:async';

import 'package:anyaudiobook/_core/navigation/app_navigator.dart';
import 'package:anyaudiobook/_core/navigation/app_pages.dart';
import 'package:anyaudiobook/book_adding/models/book_adding_progress.dart';
import 'package:anyaudiobook/home/widgets/home_screen.dart';
import 'package:anyaudiobook/library/models/library_book.dart';
import 'package:anyaudiobook/library/widgets/library_screen.dart';
import 'package:anyaudiobook/note_deletion/widgets/note_deletion_config_widget.dart';
import 'package:anyaudiobook/note_editing/widgets/note_editing_config_widget.dart';
import 'package:anyaudiobook/notes/models/book_note.dart';
import 'package:anyaudiobook/voice_download/data/voice_download_repository.dart';
import 'package:anyaudiobook/voice_download/models/voice_download_problem.dart';
import 'package:book_reader/book_reader.dart';
import 'package:flutter/foundation.dart' show LicenseEntryWithLineBreaks, LicenseRegistry;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ui/ui.dart' show BookCover;

import 'fake_book_adding.dart';
import 'fake_book_details.dart';
import 'fake_library.dart';
import 'fake_listening.dart';
import 'fake_notes.dart';
import 'fake_voice_download.dart';
import 'folds.dart';
import 'in_view.dart';
import 'pump_app.dart';
import 'sizes.dart';

/// The languages and sizes of text every page is looked at in.
final List<(Locale, double)> textSettings = [
  for (final locale in languages)
    for (final scale in const [1.0, 1.5]) (locale, scale),
];

const String _ready = '/voices';

/// One start of the app, with what a page needs.
class PageRun {
  PageRun(this.tester, this.locale);

  final WidgetTester tester;
  final Locale locale;
  final FakeBookAddingRepository adding = FakeBookAddingRepository();

  bool get russian => locale.languageCode == 'ru';

  Future<void> start({
    List<LibraryBook> books = const <LibraryBook>[],
    FakeVoiceDownloadRepository? voices,
    bool firstLaunch = false,
    bool listening = false,
    Exception? libraryFailure,
    FakeBookDetailsRepository? details,
    FakeNotes? notes,
  }) async {
    // Another start, not a rebuild of the same app.
    await tester.pumpWidget(const SizedBox.shrink());
    await pumpApp(
      tester,
      firstLaunch: firstLaunch,
      library: FakeLibraryRepository(books)..failure = libraryFailure,
      voices: voices ?? FakeVoiceDownloadRepository(directory: _ready),
      adding: adding,
      picker: FakeBookFilePicker(),
      details: details,
      notes: notes,
      listening: listening ? FakeListeningRepository([listeningBook(1)]) : null,
    );
  }

  /// The navigator above the tabs.
  AppNavigatorState get _navigator =>
      AppNavigator.rootOf(tester.element(find.byType(HomeScreen, skipOffstage: false)))!;

  Future<void> show(AppPage page) async {
    _navigator.show(page);
    await settle(tester);
  }

  /// Closes the page on top.
  Future<void> close() async {
    _navigator.change((pages) => [...pages.take(pages.length - 1)]);
    await settle(tester);
  }

  Future<void> tap(Finder finder) async {
    await tester.ensureVisible(finder);
    await tester.pump();
    await tester.tap(finder);
    await settle(tester);
  }

  Future<void> tab(String en, String ru) => tap(find.text(russian ? ru : en).last);

  Future<void> add() async {
    tester.widget<LibraryScreen>(find.byType(LibraryScreen)).onAdd();
    await settle(tester);
  }

  /// Opens a book and leaves it open, in a usual window: the listening page has tests of its own.
  Future<void> openBook({FakeNotes? notes}) async {
    final view = tester.view;
    final size = view.physicalSize;
    final features = view.displayFeatures;
    view
      ..physicalSize = const Size(412, 915) * view.devicePixelRatio
      ..displayFeatures = const [];
    await start(books: _few, listening: true, notes: notes);
    await show(ListeningPage(1));
    await close();
    view
      ..physicalSize = size
      ..displayFeatures = features;
    await settle(tester);
  }

  /// Opens the menu of a book.
  Future<void> menu() async {
    await start(books: _few.sublist(1, 2));
    final book = find.byType(BookCover).first;
    await tester.ensureVisible(book);
    await tester.pump();
    await tester.longPress(book);
    await settle(tester);
  }

  /// Opens the notes, or the sheet with the note about [sentence] over them.
  Future<void> notes({int? sentence}) async {
    await start(notes: FakeNotes(_notes));
    await tab('Notes', 'Заметки');
    if (sentence == null) return;
    NoteEditingConfigWidget.show(
      tester.element(find.byType(HomeScreen)),
      bookId: 1,
      sentence: sentence,
    );
    await settle(tester);
  }

  Future<void> check() async {
    await start();
    await add();
    adding.reading!.add(
      BookAddingReady(
        preparedBook(
          language: 'na',
          chapters: [for (var i = 0; i < 40; i++) 'A chapter with quite a long title, number $i'],
        ),
      ),
    );
    await settle(tester);
  }

  Future<void> details() async {
    await start();
    await show(BookDetailsPage(2));
  }

  Future<void> download({bool paused = false, VoiceDownloadProblem? problem}) async {
    final voices = FakeVoiceDownloadRepository(
      left: UnfinishedDownload(done: 58000000, paused: paused),
    );
    await start(voices: voices);
    if (problem != null) {
      voices.fail(VoiceDownloadException(problem));
      await settleDownload(tester);
    }
    await show(const VoiceDownloadPage());
  }
}

final List<LibraryBook> _few = [
  libraryBook(
    1,
    title: 'The Adventures of Sherlock Holmes',
    author: 'Arthur Conan Doyle',
    openedAt: DateTime(2026),
  ),
  libraryBook(2),
  libraryBook(3, title: 'The Time Machine', author: null, progress: 0),
];

final List<LibraryBook> _many = [
  for (var i = 1; i < 40; i++)
    libraryBook(i, title: 'Book number $i', openedAt: i == 1 ? DateTime(2026) : null),
];

const String _quote = 'In his eyes she eclipses and predominates the whole of her sex.';

final List<BookNote> _notes = [
  for (var sentence = 1; sentence < 4; sentence++)
    bookNote(
      sentence,
      quote: _quote,
      content: 'Watson says this first, then spends the chapter explaining it.',
    ),
  bookNote(
    2,
    bookId: 2,
    bookTitle: 'Treasure Island',
    quote: _quote * 8,
    content: 'So he does. ' * 60,
  ),
];

/// Words of the books, not of the app.
final Set<String> bookTitles = {
  for (final book in [..._few, ..._many]) book.title,
  'The Adventures of Sherlock Holmes',
  'Arthur Conan Doyle',
  'R. L. Stevenson',
  'All emotions, and that one particularly.',
  // From the terms of the voices.
  'Complementary Material',
};

/// Every page and sheet, and how to come to it.
final Map<String, Future<void> Function(PageRun run)> pages = {
  'the empty library': (run) => run.start(),
  'a few books': (run) => run.start(books: _few),
  'many books': (run) => run.start(books: _many),
  'books of which none was opened': (run) => run.start(books: _many.sublist(1)),
  'one book': (run) => run.start(books: _few.sublist(0, 1)),
  'a library that failed': (run) => run.start(libraryFailure: Exception('database')),
  'the menu of a book': (run) async {
    await run.menu();
  },
  'the question before a book is deleted': (run) async {
    await run.menu();
    await run.tap(find.text(run.russian ? 'Удалить книгу' : 'Delete book'));
  },
  'a file being read': (run) async {
    await run.start();
    await run.add();
    run.adding.reading!.add(const BookAddingReading(done: 12, total: 340));
    await settle(run.tester);
  },
  'a book to check': (run) => run.check(),
  for (final problem in BookProblem.values)
    'a file with $problem': (run) async {
      await run.start();
      await run.show(BookProblemPage(problem, colorIndex: 1));
    },
  'no room for a file': (run) async {
    await run.start();
    await run.show(BookProblemPage(null, colorIndex: 1, noSpace: true));
  },
  'details': (run) => run.details(),
  'details that failed': (run) async {
    await run.start(details: FakeBookDetailsRepository()..loadFailure = Exception('database'));
    await run.show(BookDetailsPage(2));
  },
  'the title to change': (run) async {
    await run.details();
    await run.tap(find.text('Treasure Island').last);
  },
  'the languages': (run) async {
    await run.details();
    await run.tap(find.text(run.russian ? 'Язык' : 'Language'));
  },
  'the chapters': (run) async {
    await run.check();
    await run.tap(find.text(run.russian ? 'Главы' : 'Chapters'));
  },
  'the voices of a book': (run) async {
    await run.details();
    await run.tap(find.text(run.russian ? 'Голос' : 'Voice'));
  },
  'the question before changes of a book are given up': (run) async {
    await run.details();
    await run.tap(find.text('R. L. Stevenson').last);
    await run.tester.enterText(find.byType(TextField), 'Arthur Conan Doyle');
    await run.tester.testTextInput.receiveAction(TextInputAction.done);
    await settle(run.tester);
    await run.tester.binding.handlePopRoute();
    await settle(run.tester);
  },
  'the first launch': (run) => run.start(firstLaunch: true, voices: FakeVoiceDownloadRepository()),
  'the voices': (run) async {
    await run.start();
    await run.tab('Voices', 'Голоса');
  },
  'the voices, a book open': (run) async {
    await run.openBook();
    await run.tab('Voices', 'Голоса');
  },
  'the voices before they are there': (run) async {
    await run.start(voices: FakeVoiceDownloadRepository());
    await run.tab('Voices', 'Голоса');
  },
  'the question before the voices are removed': (run) async {
    await run.start();
    await run.tab('Voices', 'Голоса');
    await run.tap(find.text(run.russian ? 'Удалить' : 'Remove'));
  },
  'the download': (run) => run.download(),
  'the download on pause': (run) => run.download(paused: true),
  for (final problem in VoiceDownloadProblem.values)
    'a download with $problem': (run) => run.download(problem: problem),
  'the terms': (run) async {
    await run.start();
    await run.show(const VoiceTermsPage());
  },
  'the licences': (run) async {
    await run.start();
    await run.show(const LicencesPage());
    // Beside the list a wide window has the first licence, read bit by bit.
    await settle(run.tester);
  },
  'a licence': (run) async {
    await run.start();
    await run.show(const LicencesPage());
    await run.tap(find.text('Supertonic 3').last);
  },
  'no notes': (run) async {
    await run.start();
    await run.tab('Notes', 'Заметки');
  },
  'notes that failed': (run) async {
    await run.start(notes: FakeNotes()..watchFailure = Exception('database'));
    await run.tab('Notes', 'Заметки');
  },
  'the notes': (run) => run.notes(),
  'the notes, a book open': (run) async {
    await run.openBook(notes: FakeNotes(_notes));
    await run.tab('Notes', 'Заметки');
  },
  'a new note': (run) => run.notes(sentence: 0),
  'a note to edit': (run) => run.notes(sentence: 2),
  'the question before a note is given up': (run) async {
    await run.notes(sentence: 0);
    await run.tester.enterText(find.byType(TextField), 'So he does.');
    await run.tester.pump();
    await run.tester.binding.handlePopRoute();
    await settle(run.tester);
  },
  'the question before a note is deleted': (run) async {
    await run.notes();
    unawaited(
      NoteDeletionConfigWidget.show(run.tester.element(find.byType(HomeScreen)), _notes.first.id),
    );
    await settle(run.tester);
  },
};

/// Flutter's own pages: what is cut off there is not the app's.
bool isOurs(String page) => !page.contains('licence');

/// Whether no page, sheet or dialog is over [element].
bool isOnTop(Element element) {
  for (var route = ModalRoute.of(element); route != null;) {
    if (!route.isCurrent) return false;
    final navigator = route.navigator?.context;
    route = navigator == null ? null : ModalRoute.of(navigator);
  }
  return true;
}

/// One licence for Flutter's list, in place of all that the packages bring.
void useOneLicence() {
  LicenseRegistry.reset();
  LicenseRegistry.addLicense(
    () => Stream.value(
      LicenseEntryWithLineBreaks(const ['Supertonic 3'], 'Kept with the voices. ' * 80),
    ),
  );
}

/// The buttons of the page, sheet or dialog on top.
List<Element> buttonsOnTop() => find
    .byWidgetPredicate((widget) => widget is ButtonStyleButton || widget is IconButton)
    .evaluate()
    .where(isOnTop)
    .toList();

/// Brings every button on top into sight, and has [check] look at it there. [onScroll] looks at the
/// page each time it has moved.
///
/// The elements themselves are asked: a finder would go through all of the app for each question.
Future<void> forEachButton(
  WidgetTester tester, {
  required void Function(Element button) check,
  required VoidCallback onScroll,
}) async {
  for (final button in buttonsOnTop()) {
    // It may have gone while the page scrolled.
    if (!button.mounted) continue;
    final before = rectOf(button);
    await Scrollable.ensureVisible(button);
    await tester.pump();
    if (!button.mounted) continue;
    if (rectOf(button) != before) onScroll();
    check(button);
  }
}

/// Expects the [page] on show to stand clear of the [fold], if there is one, also while it scrolls,
/// with nothing cut off and no word broken.
Future<void> expectFits(WidgetTester tester, String page, String reason, {Rect? fold}) async {
  void expectClear() {
    expect(tester.takeException(), isNull, reason: reason);
    if (fold != null) expectClearOfFold(tester, fold, reason: reason);
  }

  expectClear();
  if (isOurs(page)) expectWholeWords(tester, except: bookTitles, reason: reason);
  // Every button can be brought into sight whole, and is large enough to hit.
  await forEachButton(
    tester,
    onScroll: expectClear,
    check: (button) {
      if (!isOurs(page)) return;
      expectShown(tester, button, reason: reason);
      final target = (button.renderObject! as RenderBox).size;
      expect(target.shortestSide, greaterThanOrEqualTo(48), reason: '$button $reason');
    },
  );
}
