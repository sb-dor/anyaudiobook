import 'package:anyaudiobook/notes/data/notes_repository.dart';
import 'package:anyaudiobook/notes/models/note_passage.dart';
import 'package:bloc/bloc.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'note_passage_bloc.freezed.dart';

/// Events of [NotePassageBloc].
@freezed
sealed class NotePassageEvent with _$NotePassageEvent {
  /// Reads the passage.
  const factory NotePassageEvent.load() = _NotePassage$LoadEvent;
}

/// States of [NotePassageBloc]. The data is `null` until the passage is read; without it a note is
/// shown with its own sentence only.
@freezed
sealed class NotePassageState with _$NotePassageState {
  /// Nothing is running.
  const factory NotePassageState.idle({required NotePassage? data}) = NotePassage$IdleState;

  /// The passage is being read.
  const factory NotePassageState.processing({required NotePassage? data}) =
      NotePassage$ProcessingState;

  /// The passage is read.
  const factory NotePassageState.successful({required NotePassage? data}) =
      NotePassage$SuccessfulState;

  /// The passage could not be read.
  const factory NotePassageState.error({required NotePassage? data, required Object error}) =
      NotePassage$ErrorState;
}

/// What stands in the book around the sentence of one note.
final class NotePassageBloc extends Bloc<NotePassageEvent, NotePassageState> {
  NotePassageBloc({required this._repository, required this._bookId, required this._sentence})
    : super(const NotePassageState.idle(data: null)) {
    on<NotePassageEvent>(
      (event, emit) => switch (event) {
        final _NotePassage$LoadEvent event => _notePassage$LoadEvent(event, emit),
      },
    );
  }

  final INotesRepository _repository;
  final int _bookId;
  final int _sentence;

  /// Reads the passage.
  Future<void> _notePassage$LoadEvent(
    _NotePassage$LoadEvent event,
    Emitter<NotePassageState> emit,
  ) async {
    try {
      emit(NotePassageState.processing(data: state.data));
      final passage = await _repository.passage(bookId: _bookId, sentence: _sentence);
      emit(NotePassageState.successful(data: passage));
    } on Object catch (error, stackTrace) {
      addError(error, stackTrace);
      emit(NotePassageState.error(data: state.data, error: error));
    } finally {
      emit(NotePassageState.idle(data: state.data));
    }
  }
}
