import 'package:anyaudiobook/note_editing/data/note_editing_repository.dart';
import 'package:anyaudiobook/note_editing/models/note_draft.dart';
import 'package:clock/clock.dart';
import 'package:database/database.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

import '../helpers/book_rows.dart';

void main() {
  late AppDatabase database;
  late NoteEditingRepositoryImpl repository;
  late int emma;

  setUp(() async {
    database = AppDatabase(NativeDatabase.memory());
    repository = NoteEditingRepositoryImpl(database: database);
    emma = await insertBook(database, chapters: const ['One', 'Two', 'Three', 'Four']);
  });

  tearDown(() => database.close());

  Future<List<Note>> rows() => database.select(database.notes).get();

  Future<void> saveAt(DateTime time, String content, {int? id, int sentence = 2}) => withClock(
    Clock.fixed(time),
    () => repository.save(id: id, bookId: emma, sentence: sentence, content: content),
  );

  final morning = DateTime.utc(2026, 12, 25, 8);
  final evening = DateTime.utc(2026, 12, 25, 20);

  test('a sentence without a note gives its words and nothing written', () async {
    expect(
      await repository.load(bookId: emma, sentence: 2),
      const NoteDraft(id: null, quote: 'Three', content: ''),
    );
  });

  test('a new note keeps the words of its sentence, the text and the time', () async {
    await saveAt(morning, 'Why three?');
    final note = (await rows()).single;
    expect(
      (note.bookId, note.sentence, note.quote, note.content),
      (emma, 2, 'Three', 'Why three?'),
    );
    expect(note.createdAt.toUtc(), morning);
    expect(note.updatedAt.toUtc(), morning);
  });

  test('the note of a sentence is found by the sentence and by its id', () async {
    await saveAt(morning, 'Why three?');
    final id = (await rows()).single.id;
    final draft = NoteDraft(id: id, quote: 'Three', content: 'Why three?');
    expect(await repository.load(bookId: emma, sentence: 2), draft);
    expect(await repository.load(id: id, bookId: emma, sentence: 2), draft);
  });

  test('of several notes about a sentence the first is meant, and each by its id', () async {
    await saveAt(morning, 'first');
    await saveAt(evening, 'second');
    final [first, second] = await rows();
    expect((await repository.load(bookId: emma, sentence: 2)).id, first.id);
    expect((await repository.load(id: second.id, bookId: emma, sentence: 2)).content, 'second');
  });

  test('a note is changed, with the time of the change; the others stay', () async {
    await saveAt(morning, 'Why three?');
    await saveAt(morning, 'Another', sentence: 3);
    final id = (await rows()).first.id;
    await saveAt(evening, 'Because.', id: id);
    final [changed, other] = await rows();
    expect((changed.id, changed.content, changed.quote), (id, 'Because.', 'Three'));
    expect(changed.createdAt.toUtc(), morning);
    expect(changed.updatedAt.toUtc(), evening);
    expect(other.content, 'Another');
  });

  test('every character is kept', () async {
    final text = '${'👩‍👩‍👧 ' * 2499}а\nб';
    await saveAt(morning, text);
    expect((await repository.load(bookId: emma, sentence: 2)).content, text);
  });

  test('what is gone cannot be read or saved', () async {
    await saveAt(morning, 'Why three?');
    final id = (await rows()).single.id;
    await expectLater(repository.load(bookId: emma, sentence: 40), throwsStateError);
    await expectLater(repository.load(id: id + 1, bookId: emma, sentence: 2), throwsStateError);
    await expectLater(saveAt(evening, 'x', sentence: 40), throwsStateError);
    await expectLater(saveAt(evening, 'x', id: id + 1), throwsStateError);
    expect((await rows()).single.content, 'Why three?');
  });

  test('neither a draft nor a failure says the words of the book or of the listener', () async {
    await saveAt(morning, 'My secret');
    final id = (await rows()).single.id;
    expect('${await repository.load(bookId: emma, sentence: 2)}', 'NoteDraft{id: $id}');
    for (final change in const ['INSERT', 'UPDATE']) {
      await database.customStatement('''
        CREATE TRIGGER refuse$change BEFORE $change ON notes
        BEGIN SELECT RAISE(ABORT, 'refused'); END
      ''');
    }
    final silent = throwsA(
      isA<DatabaseException>().having(
        (error) => '$error',
        'text',
        allOf(contains('refused'), isNot(contains('secret')), isNot(contains('Four'))),
      ),
    );
    await expectLater(saveAt(evening, 'A secret', sentence: 3), silent);
    await expectLater(saveAt(evening, 'A secret', id: id), silent);
  });
}
