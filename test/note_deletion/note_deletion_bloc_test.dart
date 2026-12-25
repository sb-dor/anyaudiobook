import 'dart:async';

import 'package:anyaudiobook/note_deletion/bloc/note_deletion_bloc.dart';
import 'package:flutter_test/flutter_test.dart';

import '../helpers/fake_notes.dart';

void main() {
  late FakeNotes repository;
  late NoteDeletionBloc bloc;

  setUp(() {
    repository = FakeNotes([bookNote(5, id: 7), bookNote(6, id: 8)]);
    bloc = NoteDeletionBloc(repository: repository, noteId: 7);
  });

  tearDown(() => bloc.close());

  test('deletes the note once, also by two quick taps', () async {
    repository.gate = Completer<void>();
    bloc
      ..add(const NoteDeletionEvent.delete())
      ..add(const NoteDeletionEvent.delete());
    await pumpEventQueue();
    expect(bloc.state, isA<NoteDeletion$ProcessingState>());
    repository.gate!.complete();
    await pumpEventQueue();
    bloc.add(const NoteDeletionEvent.delete());
    await pumpEventQueue();
    expect(repository.deleted, [7]);
    expect(repository.notes.single.id, 8);
    expect(bloc.state.data.deleted, isTrue);
  });

  test('a failure is told until the next try', () async {
    repository.deleteFailure = Exception('disk');
    bloc.add(const NoteDeletionEvent.delete());
    await pumpEventQueue();
    expect((bloc.state.data.failed, bloc.state.data.deleted), (true, false));
    repository.deleteFailure = null;
    bloc.add(const NoteDeletionEvent.delete());
    await pumpEventQueue();
    expect((bloc.state.data.failed, bloc.state.data.deleted), (false, true));
  });
}
