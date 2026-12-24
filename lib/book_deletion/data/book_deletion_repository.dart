import 'package:database/database.dart';
import 'package:drift/drift.dart';

/// What is lost with a book, besides the book.
typedef BookLosses = ({int notes, int savedPlaces});

/// Takes books out of the library.
abstract interface class IBookDeletionRepository {
  /// How many notes and saved places the book [id] has.
  Future<BookLosses> losses(int id);

  /// Deletes the book [id] with its text, notes and saved places; the file it was added from is
  /// not the app's and stays.
  Future<void> delete(int id);
}

/// [IBookDeletionRepository] over the app's database.
final class BookDeletionRepositoryImpl implements IBookDeletionRepository {
  const BookDeletionRepositoryImpl({required this._database});

  final AppDatabase _database;

  @override
  Future<BookLosses> losses(int id) async {
    final row = await _database
        .customSelect(
          'SELECT (SELECT COUNT(*) FROM notes WHERE book_id = ?1) AS notes, '
          '(SELECT COUNT(*) FROM saved_places WHERE book_id = ?1) AS saved_places',
          variables: [Variable<int>(id)],
        )
        .getSingle();
    return (notes: row.read<int>('notes'), savedPlaces: row.read<int>('saved_places'));
  }

  // Everything else of the book goes with its row, by the foreign keys.
  @override
  Future<void> delete(int id) =>
      (_database.delete(_database.books)..where((book) => book.id.equals(id))).go();
}
