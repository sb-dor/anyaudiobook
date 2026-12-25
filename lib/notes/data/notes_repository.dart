import 'package:anyaudiobook/notes/models/book_note.dart';
import 'package:anyaudiobook/notes/models/note_passage.dart';
import 'package:database/database.dart';
import 'package:drift/drift.dart';
import 'package:flutter/foundation.dart' show listEquals;

/// The notes, to look at.
abstract interface class INotesRepository {
  /// All notes by book: the books as in the library, the notes of each in the order of its text. Comes
  /// again after every change.
  Stream<List<BookNote>> watchAll();

  /// The notes in the book [bookId], in its order. Comes again after every change.
  Stream<List<BookNote>> watchBook(int bookId);

  /// What stands around [sentence] of the book [bookId]. Fails when there is no such sentence.
  Future<NotePassage> passage({required int bookId, required int sentence});
}

/// This many sentences at each side of the one with a note are shown with it.
const int _around = 2;

/// [INotesRepository] over the app's database.
final class NotesRepositoryImpl implements INotesRepository {
  const NotesRepositoryImpl({required this._database});

  final AppDatabase _database;

  @override
  Stream<List<BookNote>> watchAll() {
    final books = _database.books;
    return _watch((query) {
      query.orderBy([
        // As in LibraryRepositoryImpl.
        OrderingTerm.asc(books.openedAt.isNull()),
        OrderingTerm.desc(books.openedAt),
        OrderingTerm.desc(books.addedAt),
        OrderingTerm.desc(books.id),
        ..._inTheText,
      ]);
    });
  }

  @override
  Stream<List<BookNote>> watchBook(int bookId) => _watch((query) {
    query
      ..where(_database.notes.bookId.equals(bookId))
      ..orderBy(_inTheText);
  });

  List<OrderingTerm> get _inTheText => <OrderingTerm>[
    OrderingTerm.asc(_database.notes.sentence),
    OrderingTerm.asc(_database.notes.id),
  ];

  Stream<List<BookNote>> _watch(
    void Function(JoinedSelectStatement<HasResultSet, Object?> query) narrow,
  ) {
    final AppDatabase(:notes, :books, :sentences) = _database;
    final query = _database.select(notes).join([
      innerJoin(books, books.id.equalsExp(notes.bookId)),
      innerJoin(
        sentences,
        sentences.bookId.equalsExp(notes.bookId) & sentences.position.equalsExp(notes.sentence),
      ),
    ]);
    narrow(query);
    return query
        .map((row) {
          final note = row.readTable(notes);
          return BookNote(
            id: note.id,
            bookId: note.bookId,
            bookTitle: row.readTable(books).title,
            sentence: note.sentence,
            quote: note.quote,
            content: note.content,
            chapter: row.readTable(sentences).chapter + 1,
          );
        })
        .watch()
        // The place in a book that is read changes with every sentence, the notes do not.
        .distinct(listEquals);
  }

  @override
  Future<NotePassage> passage({required int bookId, required int sentence}) =>
      _database.transaction(() async {
        final AppDatabase(:sentences, :chapters) = _database;
        final rows =
            await (_database.select(sentences)
                  ..where(
                    (row) =>
                        row.bookId.equals(bookId) &
                        row.position.isBetweenValues(sentence - _around, sentence + _around),
                  )
                  ..orderBy([(row) => OrderingTerm.asc(row.position)]))
                .get();
        final about = rows.where((row) => row.position == sentence).firstOrNull;
        if (about == null) throw StateError('There is no such sentence');
        final chapter =
            await (_database.select(chapters)
                  ..where((row) => row.bookId.equals(bookId) & row.position.equals(about.chapter)))
                .getSingle();
        String words(bool Function(int position) test) => <String>[
          for (final row in rows)
            if (row.paragraph == about.paragraph && test(row.position)) row.content,
        ].join(' ');
        return NotePassage(
          chapterTitle: chapter.title,
          before: words((position) => position < sentence),
          after: words((position) => position > sentence),
        );
      });
}
