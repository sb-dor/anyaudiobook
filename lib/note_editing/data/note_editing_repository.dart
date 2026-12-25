import 'package:anyaudiobook/note_editing/models/note_draft.dart';
import 'package:clock/clock.dart';
import 'package:database/database.dart';
import 'package:drift/drift.dart';

/// Writes notes about the sentences of books.
abstract interface class INoteEditingRepository {
  /// The note [id], or without one the note of [sentence] in the book [bookId], or a new one when it
  /// has none. Fails when there is no such note or sentence.
  Future<NoteDraft> load({int? id, required int bookId, required int sentence});

  /// Saves [content] as the note [id], or without one as a new note about [sentence] of the book
  /// [bookId]. Fails when nothing was saved: the note or the sentence is gone.
  Future<void> save({int? id, required int bookId, required int sentence, required String content});
}

/// [INoteEditingRepository] over the app's database.
///
/// A new note gets the words of its sentence from the text of the book, by the database itself.
final class NoteEditingRepositoryImpl implements INoteEditingRepository {
  const NoteEditingRepositoryImpl({required this._database});

  final AppDatabase _database;

  @override
  Future<NoteDraft> load({int? id, required int bookId, required int sentence}) =>
      _database.transaction(() async {
        final note =
            await (_database.select(_database.notes)
                  ..where(
                    (note) => id == null
                        ? note.bookId.equals(bookId) & note.sentence.equals(sentence)
                        : note.id.equals(id),
                  )
                  ..orderBy([(note) => OrderingTerm.asc(note.id)])
                  ..limit(1))
                .getSingleOrNull();
        if (note != null) return NoteDraft(id: note.id, quote: note.quote, content: note.content);
        if (id != null) throw StateError('There is no such note');
        final about =
            await (_database.select(_database.sentences)
                  ..where((row) => row.bookId.equals(bookId) & row.position.equals(sentence)))
                .getSingleOrNull();
        if (about == null) throw StateError('There is no such sentence');
        return NoteDraft(id: null, quote: about.content, content: '');
      });

  @override
  Future<void> save({
    int? id,
    required int bookId,
    required int sentence,
    required String content,
  }) => _database.transaction(() async {
    final now = clock.now();
    final saved = id == null
        ? await _add(bookId, sentence, content, now)
        : await (_database.update(_database.notes)..where((note) => note.id.equals(id))).write(
            NotesCompanion(content: Value(content), updatedAt: Value(now)),
          );
    if (saved == 0) throw StateError('No note was saved');
  });

  Future<int> _add(int bookId, int sentence, String content, DateTime now) async {
    final AppDatabase(:notes, :sentences) = _database;
    final written = Variable<String>(content);
    final time = Variable<DateTime>(now);
    final about = _database.selectOnly(sentences)
      ..addColumns([sentences.bookId, sentences.position, sentences.content, written, time])
      ..where(sentences.bookId.equals(bookId) & sentences.position.equals(sentence));
    await _database
        .into(notes)
        .insertFromSelect(
          about,
          columns: {
            notes.bookId: sentences.bookId,
            notes.sentence: sentences.position,
            notes.quote: sentences.content,
            notes.content: written,
            notes.createdAt: time,
            notes.updatedAt: time,
          },
        );
    final added = await _database.customSelect('SELECT changes() AS added').getSingle();
    return added.read<int>('added');
  }
}
