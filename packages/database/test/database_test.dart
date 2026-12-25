import 'dart:io';

import 'package:database/database.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

/// Something that must never be found in an error.
const String secret = 'Secret Words Of A Book';

BooksCompanion book({String hash = 'hash', String title = 'Title'}) => BooksCompanion.insert(
  title: title,
  language: 'en',
  format: 'txt',
  sourceHash: hash,
  colorIndex: 0,
  sentenceCount: 1,
  addedAt: DateTime.utc(2026),
);

/// A book with one of everything that belongs to it.
Future<int> addBook(AppDatabase database, String hash) async {
  final id = await database.into(database.books).insert(book(hash: hash));
  await database
      .into(database.chapters)
      .insert(
        ChaptersCompanion.insert(
          bookId: id,
          position: 0,
          title: 'One',
          titleSpoken: true,
          firstSentence: 0,
          sentenceCount: 1,
        ),
      );
  await database
      .into(database.sentences)
      .insert(
        SentencesCompanion.insert(bookId: id, position: 0, chapter: 0, paragraph: 0, content: 'A.'),
      );
  await database
      .into(database.notes)
      .insert(
        NotesCompanion.insert(
          bookId: id,
          sentence: 0,
          quote: 'A.',
          content: 'A note',
          createdAt: DateTime.utc(2026),
          updatedAt: DateTime.utc(2026),
        ),
      );
  await database
      .into(database.savedPlaces)
      .insert(
        SavedPlacesCompanion.insert(
          bookId: id,
          sentence: 0,
          quote: 'A.',
          createdAt: DateTime.utc(2026),
        ),
      );
  return id;
}

/// The book of every row that belongs to a book, table by table.
Future<List<List<int>>> owners(AppDatabase database) async => <List<int>>[
  (await database.select(database.chapters).get()).map((row) => row.bookId).toList(),
  (await database.select(database.sentences).get()).map((row) => row.bookId).toList(),
  (await database.select(database.notes).get()).map((row) => row.bookId).toList(),
  (await database.select(database.savedPlaces).get()).map((row) => row.bookId).toList(),
];

/// Matches the database's own error, with nothing of the statement's values in it.
final Matcher failsWithoutValues = throwsA(
  isA<DatabaseException>().having(
    (error) => '$error',
    'text',
    allOf(contains('SqliteException('), isNot(contains(secret)), isNot(contains('parameters'))),
  ),
);

void main() {
  late AppDatabase database;

  setUp(() => database = AppDatabase(NativeDatabase.memory()));
  tearDown(() => database.close());

  test('a new book is not started, not finished and never opened', () async {
    await database.into(database.books).insert(book());

    final row = await database.select(database.books).getSingle();

    expect(row.currentSentence, 0);
    expect(row.finished, isFalse);
    expect(row.openedAt, isNull);
    expect(row.author, isNull);
    expect(row.voice, isNull);
  });

  test('deleting a book deletes all that belongs to it, and nothing of another', () async {
    final first = await addBook(database, 'first');
    final second = await addBook(database, 'second');

    await (database.delete(database.books)..where((book) => book.id.equals(first))).go();

    expect(await owners(database), List<List<int>>.filled(4, <int>[second]));
  });

  test('a sentence of a book has one saved place at most', () async {
    final id = await addBook(database, 'first');

    await expectLater(
      database
          .into(database.savedPlaces)
          .insert(
            SavedPlacesCompanion.insert(
              bookId: id,
              sentence: 0,
              quote: secret,
              createdAt: DateTime.utc(2026),
            ),
          ),
      failsWithoutValues,
    );
    expect(await database.select(database.savedPlaces).get(), hasLength(1));
  });

  test('nothing can belong to a book that is not there', () async {
    await expectLater(
      database
          .into(database.sentences)
          .insert(
            SentencesCompanion.insert(
              bookId: 7,
              position: 0,
              chapter: 0,
              paragraph: 0,
              content: secret,
            ),
          ),
      failsWithoutValues,
    );
  });

  test('two books cannot come from the same file', () async {
    await database.into(database.books).insert(book());

    await expectLater(
      database.into(database.books).insert(book(title: secret)),
      failsWithoutValues,
    );
  });

  test('a failed batch does not carry its values either', () async {
    await expectLater(
      database.batch(
        (batch) => batch.insertAll(database.books, <BooksCompanion>[book(), book(title: secret)]),
      ),
      failsWithoutValues,
    );
    expect(await database.select(database.books).get(), isEmpty);
  });

  /// Puts a database in [file], on its own isolate, in the place of the one in memory.
  Future<void> openInBackground(File file) async {
    // Closed first: drift counts the open ones.
    await database.close();
    database = AppDatabase(NativeDatabase.createBackgroundConnection(file));
  }

  Future<Directory> temporaryDirectory() async {
    final directory = await Directory.systemTemp.createTemp('database_test');
    addTearDown(() => directory.delete(recursive: true));
    return directory;
  }

  test('an error from the database isolate does not carry the values', () async {
    final directory = await temporaryDirectory();
    await openInBackground(File('${directory.path}/books.sqlite'));
    await database.into(database.books).insert(book());

    await expectLater(
      database.into(database.books).insert(book(title: secret)),
      failsWithoutValues,
    );
  });

  test('a folder that cannot be made is not named in the error', () async {
    final directory = await temporaryDirectory();
    // A file where a folder is needed.
    File('${directory.path}/taken').writeAsStringSync('');
    await openInBackground(File('${directory.path}/taken/inner/books.sqlite'));

    await expectLater(
      database.select(database.books).get(),
      throwsA(
        isA<DatabaseException>().having(
          (error) => '$error',
          'text',
          allOf(contains('FileSystemException'), isNot(contains(directory.path))),
        ),
      ),
    );
  });

  test('a corrupt file fails without the statement that met it', () async {
    final directory = await temporaryDirectory();
    final file = File('${directory.path}/books.sqlite')..writeAsStringSync('not a database ' * 100);
    await openInBackground(file);

    await expectLater(
      database.select(database.books).get(),
      throwsA(
        isA<DatabaseException>()
            .having((error) => error.resultCode, 'code', 26)
            .having(
              (error) => '$error',
              'text',
              allOf(isNot(contains('Causing statement')), isNot(contains(directory.path))),
            ),
      ),
    );
  });

  test('a full disk arrives as SQLite names it, and the database works on', () async {
    final directory = await temporaryDirectory();
    await openInBackground(File('${directory.path}/books.sqlite'));
    final id = await database.into(database.books).insert(book());
    final pages = await database.customSelect('PRAGMA page_count').getSingle();
    // No room to grow by more than a little.
    await database.customStatement(
      'PRAGMA max_page_count = ${(pages.data.values.single as int) + 8}',
    );

    await expectLater(
      database.transaction(() async {
        for (var i = 0; i < 100; i++) {
          await database.batch(
            (batch) => batch.insertAll(database.sentences, <SentencesCompanion>[
              for (var j = i * 10; j < i * 10 + 10; j++)
                SentencesCompanion.insert(
                  bookId: id,
                  position: j,
                  chapter: 0,
                  paragraph: 0,
                  content: secret * 20,
                ),
            ]),
          );
        }
      }),
      throwsA(
        isA<DatabaseException>()
            .having((error) => error.resultCode, 'code', 13)
            .having((error) => '$error', 'text', isNot(contains(secret))),
      ),
    );

    expect(await database.select(database.sentences).get(), isEmpty);
    await database.into(database.books).insert(book(hash: 'another'));
  });
}
