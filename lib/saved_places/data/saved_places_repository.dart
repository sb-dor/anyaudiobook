import 'package:anyaudiobook/saved_places/models/saved_place.dart';
import 'package:clock/clock.dart';
import 'package:database/database.dart' hide SavedPlace;
import 'package:drift/drift.dart';

/// The sentences the listener marked to come back to.
abstract interface class ISavedPlacesRepository {
  /// The places in the book [bookId], in its order. Comes again after every change.
  Stream<List<SavedPlace>> watch(int bookId);

  /// Marks [sentence] of the book [bookId], or takes its mark away. Fails when it did neither: there
  /// is no such sentence.
  Future<void> toggle(int bookId, int sentence);
}

/// [ISavedPlacesRepository] over the app's database.
///
/// Only which sentence is marked, and when, is the listener's. The words and the chapter are read from
/// the text of the book, where a tap on the place leads: the two cannot say different things. The copy
/// of the words that the table asks for is made by the database from the same text.
final class SavedPlacesRepositoryImpl implements ISavedPlacesRepository {
  const SavedPlacesRepositoryImpl({required this._database});

  final AppDatabase _database;

  @override
  Stream<List<SavedPlace>> watch(int bookId) {
    final AppDatabase(:savedPlaces, :sentences) = _database;
    final query =
        _database.select(savedPlaces).join([
            innerJoin(
              sentences,
              sentences.bookId.equalsExp(savedPlaces.bookId) &
                  sentences.position.equalsExp(savedPlaces.sentence),
            ),
          ])
          ..where(savedPlaces.bookId.equals(bookId))
          ..orderBy([OrderingTerm.asc(savedPlaces.sentence)]);
    return query.map((row) {
      final place = row.readTable(savedPlaces);
      final sentence = row.readTable(sentences);
      return SavedPlace(
        sentence: place.sentence,
        quote: sentence.content,
        chapter: sentence.chapter + 1,
        createdAt: place.createdAt,
      );
    }).watch();
  }

  @override
  Future<void> toggle(int bookId, int sentence) => _database.transaction(() async {
    final AppDatabase(:savedPlaces, :sentences) = _database;
    final removed = await (_database.delete(
      savedPlaces,
    )..where((place) => place.bookId.equals(bookId) & place.sentence.equals(sentence))).go();
    if (removed > 0) return;
    final now = Variable<DateTime>(clock.now());
    final marked = _database.selectOnly(sentences)
      ..addColumns([sentences.bookId, sentences.position, sentences.content, now])
      ..where(sentences.bookId.equals(bookId) & sentences.position.equals(sentence));
    await _database
        .into(savedPlaces)
        .insertFromSelect(
          marked,
          columns: {
            savedPlaces.bookId: sentences.bookId,
            savedPlaces.sentence: sentences.position,
            savedPlaces.quote: sentences.content,
            savedPlaces.createdAt: now,
          },
        );
    final added = await _database.customSelect('SELECT changes() AS added').getSingle();
    if (added.read<int>('added') == 0) throw StateError('No place was saved');
  });
}
