import 'package:anyaudiobook/book_deletion/data/book_deletion_repository.dart';
import 'package:anyaudiobook/library/data/library_repository.dart';
import 'package:database/database.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

import '../helpers/book_rows.dart';

void main() {
  late AppDatabase database;
  late BookDeletionRepositoryImpl repository;

  setUp(() {
    database = AppDatabase(NativeDatabase.memory());
    repository = BookDeletionRepositoryImpl(database: database);
  });

  tearDown(() => database.close());

  test('what goes with a book is counted, of that book only', () async {
    final id = await insertBook(database, notes: 3, savedPlaces: 2);
    await insertBook(database, title: 'Persuasion', notes: 1, savedPlaces: 1);

    expect(await repository.losses(id), (notes: 3, savedPlaces: 2));
  });

  test('a book without notes and saved places has none', () async {
    final id = await insertBook(database);

    expect(await repository.losses(id), (notes: 0, savedPlaces: 0));
  });

  test('delete takes the book and all that belongs to it, and no other', () async {
    final id = await insertBook(database, notes: 2, savedPlaces: 1);
    await insertBook(database, title: 'Persuasion', notes: 1, savedPlaces: 1);

    await repository.delete(id);

    Future<int> rows(String table) async =>
        (await database.customSelect('SELECT COUNT(*) AS count FROM $table').getSingle()).read<int>(
          'count',
        );
    expect(await rows('books'), 1);
    expect(await rows('chapters'), 2);
    expect(await rows('sentences'), 2);
    expect(await rows('notes'), 1);
    expect(await rows('saved_places'), 1);
  });

  test('the library hears of a deleted book at once', () async {
    final id = await insertBook(database);
    final library = LibraryRepositoryImpl(database: database);
    final books = expectLater(
      library.watchBooks().map((books) => books.length),
      emitsInOrder(<int>[1, 0]),
    );
    await pumpEventQueue();

    await repository.delete(id);

    await books;
  });

  test('a book that is gone already is deleted without a failure', () async {
    await expectLater(repository.delete(7), completes);
  });
}
