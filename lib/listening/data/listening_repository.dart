import 'package:anyaudiobook/book_details/data/book_details_repository.dart';
import 'package:anyaudiobook/listening/models/listening_book.dart';
import 'package:clock/clock.dart';
import 'package:database/database.dart';
import 'package:drift/drift.dart';

/// The books, to listen to.
abstract interface class IListeningRepository {
  /// The book [bookId], which becomes the one opened last; fails with a [BookNotFoundException] when
  /// there is none.
  Future<ListeningBook> open(int bookId);

  /// Remembers [sentence] as the one to go on from. Does nothing when the book is gone.
  Future<void> savePlace(int bookId, int sentence, {bool finished = false});

  /// Gives the book a voice of its own.
  Future<void> saveVoice(int bookId, int voice);
}

/// [IListeningRepository] over the app's database.
final class ListeningRepositoryImpl implements IListeningRepository {
  /// [defaultVoice] tells the voice of the moment for the books without one of their own.
  const ListeningRepositoryImpl({required this._database, required this._defaultVoice});

  final AppDatabase _database;
  final int Function() _defaultVoice;

  @override
  Future<ListeningBook> open(int bookId) => _database.transaction(() async {
    final changed = await _change(bookId, BooksCompanion(openedAt: Value(clock.now())));
    if (changed == 0) throw const BookNotFoundException();
    final book = await (_database.select(
      _database.books,
    )..where((book) => book.id.equals(bookId))).getSingle();
    final chapters =
        await (_database.select(_database.chapters)
              ..where((chapter) => chapter.bookId.equals(bookId))
              ..orderBy([(chapter) => OrderingTerm.asc(chapter.position)]))
            .map(
              (chapter) => BookChapter(
                title: chapter.title,
                titleSpoken: chapter.titleSpoken,
                firstSentence: chapter.firstSentence,
                sentenceCount: chapter.sentenceCount,
              ),
            )
            .get();
    final sentences =
        await (_database.select(_database.sentences)
              ..where((sentence) => sentence.bookId.equals(bookId))
              ..orderBy([(sentence) => OrderingTerm.asc(sentence.position)]))
            .map((sentence) => BookSentence(text: sentence.content, paragraph: sentence.paragraph))
            .get();
    return ListeningBook(
      id: bookId,
      title: book.title,
      language: book.language,
      voice: book.voice ?? _defaultVoice(),
      usesDefaultVoice: book.voice == null,
      place: book.finished ? 0 : book.currentSentence,
      chapters: chapters,
      sentences: sentences,
    );
  });

  @override
  Future<void> savePlace(int bookId, int sentence, {bool finished = false}) =>
      _change(bookId, BooksCompanion(currentSentence: Value(sentence), finished: Value(finished)));

  @override
  Future<void> saveVoice(int bookId, int voice) =>
      _change(bookId, BooksCompanion(voice: Value(voice)));

  Future<int> _change(int bookId, BooksCompanion columns) =>
      (_database.update(_database.books)..where((book) => book.id.equals(bookId))).write(columns);
}
