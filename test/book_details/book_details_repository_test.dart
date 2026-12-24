import 'package:anyaudiobook/book_details/data/book_details_repository.dart';
import 'package:database/database.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

import '../helpers/book_rows.dart';

void main() {
  late AppDatabase database;
  late BookDetailsRepositoryImpl repository;

  setUp(() {
    database = AppDatabase(NativeDatabase.memory());
    repository = BookDetailsRepositoryImpl(database: database);
  });

  tearDown(() => database.close());

  test('a book comes with its chapter titles in order and how much of it is read', () async {
    final id = await insertBook(database, chapters: ['One', 'Two', 'Three', 'Four'], current: 1);

    final book = await repository.load(id);

    expect(book.id, id);
    expect(book.title, 'Emma');
    expect(book.author, 'Jane Austen');
    expect(book.language, 'en');
    expect(book.voice, isNull);
    expect(book.colorIndex, 3);
    expect(book.progress, .25);
    expect(book.chapters, ['One', 'Two', 'Three', 'Four']);
  });

  test('a finished book is read to the end', () async {
    final id = await insertBook(database, finished: true);

    expect((await repository.load(id)).progress, 1);
  });

  test('a save changes the four fields of that book only', () async {
    final id = await insertBook(database, current: 1);
    final other = await insertBook(database, title: 'Persuasion');

    await repository.save(id, title: 'Эмма', author: null, language: 'ru', voice: 4);

    final book = await repository.load(id);
    expect(
      (book.title, book.author, book.language, book.voice, book.progress),
      ('Эмма', null, 'ru', 4, .5),
    );
    expect((await repository.load(other)).title, 'Persuasion');
  });

  test('a book that is not there is said to be gone, when loaded and when saved', () async {
    await expectLater(repository.load(7), throwsA(isA<BookNotFoundException>()));
    await expectLater(
      repository.save(7, title: 'a', author: null, language: 'en', voice: null),
      throwsA(isA<BookNotFoundException>()),
    );
  });
}
