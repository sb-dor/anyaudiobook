import 'package:anyaudiobook/library/data/library_repository.dart';
import 'package:anyaudiobook/library/models/library_book.dart';
import 'package:database/database.dart';
import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late AppDatabase database;
  late LibraryRepositoryImpl repository;

  setUp(() {
    database = AppDatabase(NativeDatabase.memory());
    repository = LibraryRepositoryImpl(database: database);
  });

  tearDown(() => database.close());

  /// Adds a book whose chapters hold [chapters] sentences each, each sentence named after its
  /// position.
  Future<int> addBook(
    String title, {
    required DateTime addedAt,
    DateTime? openedAt,
    List<int> chapters = const <int>[2],
    int current = 0,
    bool finished = false,
    String? author,
  }) async {
    final count = chapters.fold(0, (sum, size) => sum + size);
    final id = await database
        .into(database.books)
        .insert(
          BooksCompanion.insert(
            title: title,
            author: Value(author),
            language: 'en',
            format: 'txt',
            sourceHash: title,
            colorIndex: 3,
            sentenceCount: count,
            currentSentence: Value(current),
            finished: Value(finished),
            addedAt: addedAt,
            openedAt: Value(openedAt),
          ),
        );
    var first = 0;
    for (final (position, size) in chapters.indexed) {
      await database
          .into(database.chapters)
          .insert(
            ChaptersCompanion.insert(
              bookId: id,
              position: position,
              title: 'Chapter $position',
              titleSpoken: false,
              firstSentence: first,
              sentenceCount: size,
            ),
          );
      for (var sentence = first; sentence < first + size; sentence++) {
        await database
            .into(database.sentences)
            .insert(
              SentencesCompanion.insert(
                bookId: id,
                position: sentence,
                chapter: position,
                paragraph: sentence,
                content: '$title, sentence $sentence.',
              ),
            );
      }
      first += size;
    }
    return id;
  }

  DateTime day(int day) => DateTime(2026, 1, day);

  test('an empty library gives an empty list', () async {
    expect(await repository.watchBooks().first, isEmpty);
  });

  test('books come by last opened, and the never opened after them by last added', () async {
    await addBook('old, never opened', addedAt: day(1));
    await addBook('opened long ago', addedAt: day(2), openedAt: day(5));
    await addBook('new, never opened', addedAt: day(9));
    await addBook('opened last', addedAt: day(3), openedAt: day(8));

    final books = await repository.watchBooks().first;

    expect(books.map((book) => book.title), <String>[
      'opened last',
      'opened long ago',
      'new, never opened',
      'old, never opened',
    ]);
  });

  test('a book tells the chapter and the sentence it is at', () async {
    await addBook(
      'Dune',
      author: 'Frank Herbert',
      addedAt: day(1),
      openedAt: day(2),
      chapters: <int>[3, 4, 1],
      current: 4,
    );

    final book = (await repository.watchBooks().first).single;

    expect(
      book,
      LibraryBook(
        id: book.id,
        title: 'Dune',
        author: 'Frank Herbert',
        colorIndex: 3,
        chapter: 2,
        chapterCount: 3,
        currentQuote: 'Dune, sentence 4.',
        chapterProgress: .25,
        progress: .5,
        finished: false,
        openedAt: day(2),
      ),
    );
    expect(book.started, isTrue);
  });

  test('a book at its first sentence is not started, a finished one is read through', () async {
    await addBook('new', addedAt: day(2));
    await addBook('done', addedAt: day(1), current: 1, finished: true);

    final books = await repository.watchBooks().first;

    expect(books.first.started, isFalse);
    expect(books.first.progress, 0);
    expect(books.first.currentQuote, 'new, sentence 0.');
    expect(books.last.started, isTrue);
    expect(books.last.finished, isTrue);
    expect(books.last.progress, 1);
  });

  test('the list comes again when the place in a book moves', () async {
    final id = await addBook('Dune', addedAt: day(1), chapters: <int>[1, 1]);

    final chapters = expectLater(
      repository.watchBooks().map((books) => books.single.chapter),
      emitsInOrder(<int>[1, 2]),
    );
    await pumpEventQueue();
    await (database.update(
      database.books,
    )..where((book) => book.id.equals(id))).write(const BooksCompanion(currentSentence: Value(1)));
    await chapters;
  });

  test('the sentence is looked up by its key, never by reading the table', () async {
    final plan = await database
        .customSelect('EXPLAIN QUERY PLAN $libraryBooksQuery')
        .map((row) => row.read<String>('detail'))
        .get();

    expect(plan.where((step) => step.startsWith('SEARCH s ')).single, contains('PRIMARY KEY'));
    expect(plan.where((step) => step.startsWith('SCAN s')), isEmpty);
  });
}
