import 'package:anyaudiobook/book_deletion/data/book_deletion_repository.dart';
import 'package:anyaudiobook/saved_places/data/saved_places_repository.dart';
import 'package:anyaudiobook/saved_places/models/saved_place.dart';
import 'package:clock/clock.dart';
import 'package:database/database.dart' hide SavedPlace;
import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

import '../helpers/book_rows.dart';

void main() {
  late AppDatabase database;
  late SavedPlacesRepositoryImpl repository;
  late int emma;

  setUp(() async {
    database = AppDatabase(NativeDatabase.memory());
    repository = SavedPlacesRepositoryImpl(database: database);
    emma = await insertBook(database, chapters: const ['One', 'Two', 'Three', 'Four']);
  });

  tearDown(() => database.close());

  Future<List<int>> saved(int book) async =>
      (await repository.watch(book).first).map((place) => place.sentence).toList();

  test(
    'a saved place has the words of its sentence, the number of its chapter and its time',
    () async {
      await withClock(Clock.fixed(DateTime.utc(2026, 12, 25, 8)), () => repository.toggle(emma, 2));

      expect(await repository.watch(emma).first, <SavedPlace>[
        SavedPlace(
          sentence: 2,
          quote: 'Three',
          chapter: 3,
          createdAt: DateTime.utc(2026, 12, 25, 8).toLocal(),
        ),
      ]);
    },
  );

  test('saving twice on one sentence removes the mark, and a third time saves it again', () async {
    await repository.toggle(emma, 2);
    await repository.toggle(emma, 2);
    expect(await saved(emma), isEmpty);

    await repository.toggle(emma, 2);
    expect(await saved(emma), <int>[2]);
  });

  test('at the same moment, too: one saves and the other removes', () async {
    await Future.wait(<Future<void>>[for (var i = 0; i < 3; i++) repository.toggle(emma, 2)]);
    expect(await saved(emma), <int>[2]);
  });

  test('places are in the order of the book, not in that of saving', () async {
    for (final sentence in const [3, 0, 2]) {
      await repository.toggle(emma, sentence);
    }
    expect(await saved(emma), <int>[0, 2, 3]);
  });

  test('every change comes by itself, and none from the reading or another book', () async {
    final other = await insertBook(database, title: 'Persuasion');
    final seen = <int>[];
    final places = repository.watch(emma).listen((places) => seen.add(places.length));
    await pumpEventQueue();
    await repository.toggle(emma, 1);
    await pumpEventQueue();
    await database.update(database.books).write(const BooksCompanion(currentSentence: Value(3)));
    await pumpEventQueue();
    expect(seen, <int>[0, 1]);

    await repository.toggle(other, 0);
    await pumpEventQueue();
    expect(seen.last, 1);
    expect(await saved(other), <int>[0]);
    await places.cancel();
  });

  test('a sentence the book does not have is not saved, and that is a failure', () async {
    await expectLater(repository.toggle(emma, 40), throwsStateError);
    await expectLater(repository.toggle(77, 0), throwsStateError);
    expect(await database.select(database.savedPlaces).get(), isEmpty);
  });

  test('a mark the database silently leaves out is a failure', () async {
    await repository.toggle(emma, 1);
    await database.customStatement('''
      CREATE TRIGGER ignore BEFORE INSERT ON saved_places
      BEGIN SELECT RAISE(IGNORE); END
    ''');
    await expectLater(repository.toggle(emma, 3), throwsStateError);
    expect(await saved(emma), <int>[1]);
    await repository.toggle(emma, 1);
    expect(await saved(emma), isEmpty);
  });

  test('a deleted book takes its places along, and the question before it knows of them', () async {
    final other = await insertBook(database, title: 'Persuasion');
    final deletion = BookDeletionRepositoryImpl(database: database);
    await repository.toggle(emma, 0);
    await repository.toggle(emma, 3);
    await repository.toggle(other, 1);
    expect((await deletion.losses(emma)).savedPlaces, 2);

    final emptied = expectLater(
      repository.watch(emma).map((places) => places.length),
      emitsInOrder(<int>[2, 0]),
    );
    await pumpEventQueue();
    await deletion.delete(emma);

    await emptied;
    expect(await saved(other), <int>[1]);
    expect(await database.select(database.savedPlaces).get(), hasLength(1));
  });

  test('neither a place nor a failure says the words of the book', () async {
    await repository.toggle(emma, 2);
    expect('${await repository.watch(emma).first}', isNot(contains('Three')));

    await database.customStatement('''
      CREATE TRIGGER refuse BEFORE INSERT ON saved_places
      BEGIN SELECT RAISE(ABORT, 'refused'); END
    ''');
    await expectLater(
      repository.toggle(emma, 3),
      throwsA(
        isA<DatabaseException>().having(
          (error) => '$error',
          'text',
          allOf(contains('refused'), isNot(contains('Four'))),
        ),
      ),
    );
    expect(await saved(emma), <int>[2]);
  });
}
