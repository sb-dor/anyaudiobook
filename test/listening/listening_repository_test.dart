import 'package:anyaudiobook/book_details/data/book_details_repository.dart';
import 'package:anyaudiobook/listening/data/listening_repository.dart';
import 'package:clock/clock.dart';
import 'package:database/database.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

import '../helpers/book_rows.dart';

void main() {
  late AppDatabase database;
  late ListeningRepositoryImpl repository;
  var defaultVoice = 4;

  setUp(() {
    defaultVoice = 4;
    database = AppDatabase(NativeDatabase.memory());
    addTearDown(database.close);
    repository = ListeningRepositoryImpl(database: database, defaultVoice: () => defaultVoice);
  });

  Future<Book> row(int id) =>
      (database.select(database.books)..where((book) => book.id.equals(id))).getSingle();

  test('opens the text, the chapters and the place, and remembers when', () async {
    await insertBook(database, title: 'Another');
    final id = await insertBook(database, chapters: ['One', 'Two', 'Three'], current: 1, voice: 7);
    final now = DateTime(2026, 5, 4, 12);

    final book = await withClock(Clock.fixed(now), () => repository.open(id));

    expect((book.id, book.title, book.language, book.voice), (id, 'Emma', 'en', 7));
    expect(book.usesDefaultVoice, isFalse);
    expect(book.place, 1);
    expect([for (final sentence in book.sentences) sentence.text], ['One', 'Two', 'Three']);
    expect([for (final sentence in book.sentences) sentence.paragraph], [0, 1, 2]);
    expect(
      [
        for (final chapter in book.chapters)
          (chapter.title, chapter.titleSpoken, chapter.firstSentence, chapter.sentenceCount),
      ],
      [('One', true, 0, 1), ('Two', true, 1, 1), ('Three', true, 2, 1)],
    );
    expect((await row(id)).openedAt, now);
  });

  test('a book without a voice of its own is read by the default one of the moment', () async {
    final id = await insertBook(database);
    defaultVoice = 9;
    final book = await repository.open(id);
    expect((book.voice, book.usesDefaultVoice), (9, true));
  });

  test('a finished book opens at its beginning, and stays finished', () async {
    final id = await insertBook(database, current: 1, finished: true);
    expect((await repository.open(id)).place, 0);
    expect((await row(id)).finished, isTrue);
  });

  test('a book that is not there cannot be opened', () async {
    await expectLater(repository.open(5), throwsA(isA<BookNotFoundException>()));
  });

  test('saves the place and the end of one book', () async {
    final other = await insertBook(database, title: 'Another');
    final id = await insertBook(database);
    await repository.savePlace(id, 1, finished: true);
    expect(((await row(id)).currentSentence, (await row(id)).finished), (1, true));
    await repository.savePlace(id, 0);
    expect(((await row(id)).currentSentence, (await row(id)).finished), (0, false));
    expect((await row(other)).currentSentence, 0);
  });

  test('saves the voice of the book', () async {
    final id = await insertBook(database);
    await repository.saveVoice(id, 6);
    expect((await row(id)).voice, 6);
  });

  test('a place in a deleted book is no failure', () => repository.savePlace(5, 1));
}
