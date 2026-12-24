import 'package:anyaudiobook/book_details/models/book_details.dart';
import 'package:database/database.dart';
import 'package:drift/drift.dart';

/// One book of the library, to look at and to change.
abstract interface class IBookDetailsRepository {
  /// The book [id]; fails with a [BookNotFoundException] when there is none.
  Future<BookDetails> load(int id);

  /// Changes what the user may change of the book [id]; fails with a [BookNotFoundException] when
  /// there is none.
  Future<void> save(
    int id, {
    required String title,
    required String? author,
    required String language,
    required int? voice,
  });
}

/// The book is no longer in the library.
final class BookNotFoundException implements Exception {
  const BookNotFoundException();

  @override
  String toString() => 'BookNotFoundException';
}

/// [IBookDetailsRepository] over the app's database.
final class BookDetailsRepositoryImpl implements IBookDetailsRepository {
  const BookDetailsRepositoryImpl({required this._database});

  final AppDatabase _database;

  @override
  Future<BookDetails> load(int id) => _database.transaction(() async {
    final book = await (_database.select(
      _database.books,
    )..where((book) => book.id.equals(id))).getSingleOrNull();
    if (book == null) throw const BookNotFoundException();
    final chapters =
        await (_database.select(_database.chapters)
              ..where((chapter) => chapter.bookId.equals(id))
              ..orderBy([(chapter) => OrderingTerm.asc(chapter.position)]))
            .map((chapter) => chapter.title)
            .get();
    return BookDetails(
      id: id,
      title: book.title,
      author: book.author,
      language: book.language,
      voice: book.voice,
      colorIndex: book.colorIndex,
      // As the library has it.
      progress: book.finished
          ? 1
          : book.sentenceCount == 0
          ? 0
          : book.currentSentence / book.sentenceCount,
      chapters: chapters,
    );
  });

  @override
  Future<void> save(
    int id, {
    required String title,
    required String? author,
    required String language,
    required int? voice,
  }) async {
    final changed = await (_database.update(_database.books)..where((book) => book.id.equals(id)))
        .write(
          BooksCompanion(
            title: Value(title),
            author: Value(author),
            language: Value(language),
            voice: Value(voice),
          ),
        );
    if (changed == 0) throw const BookNotFoundException();
  }
}
