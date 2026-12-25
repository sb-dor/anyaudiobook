import 'package:anyaudiobook/notes/bloc/note_passage_bloc.dart';
import 'package:anyaudiobook/notes/bloc/notes_bloc.dart';
import 'package:bloc/bloc.dart' show Bloc;
import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:flutter_test/flutter_test.dart';

import '../helpers/fake_notes.dart';

void main() {
  late FakeNotes repository;

  setUp(() {
    // The queue of the app: one event at a time.
    final transformer = Bloc.transformer;
    Bloc.transformer = sequential<Object?>();
    addTearDown(() => Bloc.transformer = transformer);
    repository = FakeNotes([bookNote(5), bookNote(2, bookId: 2, bookTitle: 'Persuasion')]);
  });

  Future<NotesBloc> load({int? bookId}) async {
    final bloc = NotesBloc(repository: repository, bookId: bookId)..add(const NotesEvent.load());
    await pumpEventQueue();
    return bloc;
  }

  test('gives the notes of all books, or of one, and every change of them', () async {
    final all = await load();
    final one = await load(bookId: 1);
    expect(all.state.data.notes, repository.notes);
    expect(one.state.data.notes, [bookNote(5)]);

    await repository.save(bookId: 1, sentence: 9, content: 'new');
    await pumpEventQueue();
    expect(all.state.data.notes, hasLength(3));
    expect(one.state.data.notes, hasLength(2));
    expect(all.state, isA<Notes$IdleState>());

    await all.close();
    expect(repository.isListenedTo, isTrue);
    await one.close();
    expect(repository.isListenedTo, isFalse);
  });

  test('notes that could not be read can be asked for again', () async {
    repository.watchFailure = Exception('disk');
    final bloc = await load();
    addTearDown(bloc.close);
    expect(bloc.state.data.notes, isNull);
    expect(bloc.state.data.error, isNotNull);
    repository.watchFailure = null;
    bloc.add(const NotesEvent.load());
    await pumpEventQueue();
    expect(bloc.state.data.notes, hasLength(2));
    expect(bloc.state.data.error, isNull);
  });

  test('a passage that cannot be read is left out', () async {
    repository.passageFailure = Exception('disk');
    final bloc = NotePassageBloc(repository: repository, bookId: 1, sentence: 5)
      ..add(const NotePassageEvent.load());
    addTearDown(bloc.close);
    await pumpEventQueue();
    expect(bloc.state, const NotePassageState.idle(data: null));
    repository.passageFailure = null;
    bloc.add(const NotePassageEvent.load());
    await pumpEventQueue();
    expect(bloc.state.data, repository.around);
  });
}
