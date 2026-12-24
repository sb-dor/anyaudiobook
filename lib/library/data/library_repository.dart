import 'package:anyaudiobook/library/models/library_book.dart';
import 'package:anyaudiobook/library/models/library_book_from_row.dart';
import 'package:database/database.dart';
import 'package:meta/meta.dart';

/// The books of the library.
abstract interface class ILibraryRepository {
  /// All books, the last opened first and then those never opened, the last added first. Comes
  /// again after every change.
  Stream<List<LibraryBook>> watchBooks();
}

/// One row for each book. The only sentence read of each is the current one, found by the key of
/// the table, so the query does not grow with the length of the books.
@visibleForTesting
const String libraryBooksQuery = '''
SELECT b.id, b.title, b.author, b.color_index, b.current_sentence, b.sentence_count, b.finished,
  b.opened_at, s.content AS quote, c.position AS chapter, c.first_sentence,
  c.sentence_count AS chapter_sentences,
  (SELECT COUNT(*) FROM chapters a WHERE a.book_id = b.id) AS chapter_count
FROM books b
LEFT JOIN sentences s ON s.book_id = b.id AND s.position = b.current_sentence
LEFT JOIN chapters c ON c.book_id = b.id AND c.position = s.chapter
ORDER BY b.opened_at IS NULL, b.opened_at DESC, b.added_at DESC, b.id DESC
''';

/// [ILibraryRepository] over the app's database.
final class LibraryRepositoryImpl implements ILibraryRepository {
  const LibraryRepositoryImpl({required this._database});

  final AppDatabase _database;

  @override
  Stream<List<LibraryBook>> watchBooks() => _database
      .customSelect(
        libraryBooksQuery,
        readsFrom: {_database.books, _database.chapters, _database.sentences},
      )
      .map(libraryBookFromRow)
      .watch();
}
