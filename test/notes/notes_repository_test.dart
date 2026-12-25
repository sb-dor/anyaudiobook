import 'package:anyaudiobook/book_deletion/data/book_deletion_repository.dart';
import 'package:anyaudiobook/library/data/library_repository.dart';
import 'package:anyaudiobook/note_deletion/data/note_deletion_repository.dart';
import 'package:anyaudiobook/note_editing/data/note_editing_repository.dart';
import 'package:anyaudiobook/notes/data/notes_repository.dart';
import 'package:anyaudiobook/notes/models/book_note.dart';
import 'package:anyaudiobook/notes/models/note_passage.dart';
import 'package:database/database.dart';
import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

import '../helpers/book_rows.dart';

void main() {
  late AppDatabase database;
  late NotesRepositoryImpl repository;
  late NoteEditingRepositoryImpl editing;
  late int emma;
  late int persuasion;

  setUp(() async {
    database = AppDatabase(NativeDatabase.memory());
    repository = NotesRepositoryImpl(database: database);
    editing = NoteEditingRepositoryImpl(database: database);
    emma = await insertBook(database, chapters: const ['One', 'Two', 'Three', 'Four']);
    persuasion = await insertBook(database, title: 'Persuasion', chapters: const ['Un', 'Deux']);
  });

  tearDown(() => database.close());

  Future<void> note(int book, int sentence, [String content = 'a thought']) =>
      editing.save(bookId: book, sentence: sentence, content: content);

  Future<void> open(int book, DateTime time) => (database.update(
    database.books,
  )..where((row) => row.id.equals(book))).write(BooksCompanion(openedAt: Value(time)));

  Future<List<(int, int)>> all() async => [
    for (final note in await repository.watchAll().first) (note.bookId, note.sentence),
  ];

  test('a note has its text, the words, the chapter and the book of its sentence', () async {
    await note(emma, 2, 'Why three?');
    final expected = BookNote(
      id: 1,
      bookId: emma,
      bookTitle: 'Emma',
      sentence: 2,
      quote: 'Three',
      content: 'Why three?',
      chapter: 3,
    );
    expect(await repository.watchAll().first, <BookNote>[expected]);
    expect(await repository.watchBook(emma).first, <BookNote>[expected]);
    expect(await repository.watchBook(persuasion).first, isEmpty);
  });

  test('notes come by book, those of a book in its order; the books as in the library', () async {
    for (final (book, sentence) in [(emma, 3), (persuasion, 1), (emma, 0), (persuasion, 0)]) {
      await note(book, sentence);
    }
    Future<void> expectAsInTheLibrary() async {
      final library = LibraryRepositoryImpl(database: database);
      final books = (await library.watchBooks().first).map((book) => book.id);
      expect(await all(), [
        for (final book in books) ...[(book, 0), (book, book == emma ? 3 : 1)],
      ]);
    }

    await expectAsInTheLibrary();
    await open(emma, DateTime(2026, 12, 24));
    expect((await all()).first.$1, emma);
    await expectAsInTheLibrary();
    await open(persuasion, DateTime(2026, 12, 25));
    expect((await all()).first.$1, persuasion);
    await expectAsInTheLibrary();
  });

  test('every change comes by itself, and none from the voice that reads on', () async {
    final seen = <List<String>>[];
    final notes = repository.watchAll().listen(
      (notes) => seen.add([for (final note in notes) note.content]),
    );
    await pumpEventQueue();
    await note(emma, 1, 'first');
    await pumpEventQueue();
    await editing.save(id: 1, bookId: emma, sentence: 1, content: 'better');
    await pumpEventQueue();
    for (var sentence = 0; sentence < 4; sentence++) {
      await (database.update(database.books)..where((row) => row.id.equals(emma))).write(
        BooksCompanion(currentSentence: Value(sentence)),
      );
      await pumpEventQueue();
    }
    await NoteDeletionRepositoryImpl(database: database).delete(1);
    await pumpEventQueue();
    expect(seen, [
      <String>[],
      ['first'],
      ['better'],
      <String>[],
    ]);
    await notes.cancel();
  });

  test('only the note that is meant is deleted; one that is gone is no failure', () async {
    await note(emma, 1, 'first');
    await note(emma, 1, 'second');
    final deletion = NoteDeletionRepositoryImpl(database: database);
    await deletion.delete(1);
    await deletion.delete(1);
    expect((await repository.watchAll().first).single.content, 'second');
  });

  test('a deleted book takes its notes along, and the question before it counts them', () async {
    await note(emma, 0);
    await note(emma, 1);
    await note(persuasion, 1);
    final deletion = BookDeletionRepositoryImpl(database: database);
    expect((await deletion.losses(emma)).notes, 2);
    await deletion.delete(emma);
    expect(await all(), [(persuasion, 1)]);
  });

  test('five hundred notes in ten books come at once', () async {
    for (var i = 0; i < 10; i++) {
      final id = await insertBook(
        database,
        title: 'Book $i',
        chapters: [for (var c = 0; c < 50; c++) 'Sentence $c'],
      );
      for (var sentence = 49; sentence >= 0; sentence--) {
        await note(id, sentence, 'x' * 5000);
      }
    }
    final notes = await all();
    expect(notes, hasLength(500));
    expect({for (final note in notes) note.$1}, hasLength(10));
    for (var i = 1; i < notes.length; i++) {
      final (before, after) = (notes[i - 1], notes[i]);
      if (before.$1 == after.$1) expect(after.$2, greaterThan(before.$2));
    }
  });

  group('the passage', () {
    setUp(() async {
      // One paragraph of six sentences, and another one.
      for (var i = 4; i < 12; i++) {
        await database
            .into(database.sentences)
            .insert(
              SentencesCompanion.insert(
                bookId: emma,
                position: i,
                chapter: 3,
                paragraph: i < 10 ? 100 : 101,
                content: 'S$i.',
              ),
            );
      }
    });

    test('is what stands by the sentence in its paragraph', () async {
      expect(
        await repository.passage(bookId: emma, sentence: 7),
        const NotePassage(chapterTitle: 'Four', before: 'S5. S6.', after: 'S8. S9.'),
      );
    });

    test('ends where the paragraph does', () async {
      expect(
        await repository.passage(bookId: emma, sentence: 4),
        const NotePassage(chapterTitle: 'Four', before: '', after: 'S5. S6.'),
      );
      expect(
        await repository.passage(bookId: emma, sentence: 9),
        const NotePassage(chapterTitle: 'Four', before: 'S7. S8.', after: ''),
      );
      expect(
        await repository.passage(bookId: emma, sentence: 2),
        const NotePassage(chapterTitle: 'Three', before: '', after: ''),
      );
    });

    test('of a sentence that is not there is a failure', () async {
      await expectLater(repository.passage(bookId: emma, sentence: 90), throwsStateError);
    });
  });

  test('neither a note nor a passage says its words', () async {
    await note(emma, 2, 'My secret');
    expect('${await repository.watchAll().first}', '[BookNote{id: 1}]');
    expect('${await repository.passage(bookId: emma, sentence: 2)}', 'NotePassage{}');
  });
}
