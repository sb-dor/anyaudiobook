import 'dart:async';

import 'package:anyaudiobook/note_editing/bloc/note_editing_bloc.dart';
import 'package:anyaudiobook/note_editing/models/note_draft.dart';
import 'package:flutter_test/flutter_test.dart';

import '../helpers/fake_notes.dart';

void main() {
  late FakeNotes repository;
  late NoteEditingBloc bloc;

  setUp(() {
    repository = FakeNotes();
    bloc = NoteEditingBloc(repository: repository, bookId: 1, sentence: 5);
  });

  tearDown(() => bloc.close());

  Future<void> send(NoteEditingEvent event) async {
    bloc.add(event);
    await pumpEventQueue();
  }

  test('a sentence without a note is a new one, and is saved once by two quick taps', () async {
    await send(const NoteEditingEvent.load());
    expect(bloc.state.data.note, const NoteDraft(id: null, quote: 'Sentence 5.', content: ''));

    repository.gate = Completer<void>();
    bloc
      ..add(const NoteEditingEvent.save('a thought'))
      ..add(const NoteEditingEvent.save('a thought'));
    await pumpEventQueue();
    expect(bloc.state, isA<NoteEditing$ProcessingState>());
    await send(const NoteEditingEvent.save('a thought'));
    repository.gate!.complete();
    await pumpEventQueue();
    await send(const NoteEditingEvent.save('a thought'));
    expect(repository.saved, [(id: null, bookId: 1, sentence: 5, content: 'a thought')]);
    expect(bloc.state.data.saved, isTrue);
    expect(bloc.state, isA<NoteEditing$IdleState>());
  });

  test('the note a sentence has is changed', () async {
    repository.notes.add(bookNote(5, id: 7, content: 'old'));
    await send(const NoteEditingEvent.load());
    expect(bloc.state.data.note?.content, 'old');
    await send(const NoteEditingEvent.save('new'));
    expect(repository.saved.single.id, 7);
  });

  test('a failed save is told until the next try', () async {
    await send(const NoteEditingEvent.load());
    repository.saveFailure = Exception('disk');
    await send(const NoteEditingEvent.save('a thought'));
    expect(bloc.state.data.error, isNotNull);
    expect(bloc.state.data.saved, isFalse);
    repository.saveFailure = null;
    await send(const NoteEditingEvent.save('a thought'));
    expect(bloc.state.data.error, isNull);
    expect(bloc.state.data.saved, isTrue);
  });

  test('what could not be read can be asked for again, and is not saved before', () async {
    repository.loadFailure = Exception('disk');
    await send(const NoteEditingEvent.load());
    expect(bloc.state.data.note, isNull);
    expect(bloc.state.data.error, isNotNull);
    await send(const NoteEditingEvent.save('a thought'));
    expect(repository.saved, isEmpty);
    repository.loadFailure = null;
    await send(const NoteEditingEvent.load());
    expect(bloc.state.data.note, isNotNull);
    expect(bloc.state.data.error, isNull);
  });

  test('neither events nor states say what was written', () async {
    expect('${const NoteEditingEvent.save('a secret')}', isNot(contains('secret')));
    repository.notes.add(bookNote(5, id: 7, content: 'a secret'));
    await send(const NoteEditingEvent.load());
    expect('${bloc.state}', allOf(isNot(contains('secret')), isNot(contains('Sentence'))));
  });
}
