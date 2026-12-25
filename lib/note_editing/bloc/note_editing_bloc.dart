import 'package:anyaudiobook/note_editing/data/note_editing_repository.dart';
import 'package:anyaudiobook/note_editing/models/note_draft.dart';
import 'package:bloc/bloc.dart';
import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'note_editing_bloc.freezed.dart';

/// Events of [NoteEditingBloc]. Their `toString` says nothing of what was written.
@Freezed(toStringOverride: false)
sealed class NoteEditingEvent with _$NoteEditingEvent {
  /// Reads what there is to write about, anew after a failure.
  const factory NoteEditingEvent.load() = _NoteEditing$LoadEvent;

  /// Saves what was written.
  const factory NoteEditingEvent.save(String content) = _NoteEditing$SaveEvent;
}

/// The note that is written.
@freezed
sealed class NoteEditingData with _$NoteEditingData {
  const factory NoteEditingData({
    /// As it is saved; `null` until it is read.
    required NoteDraft? note,

    /// Why the last work failed; with a [note] it is the saving that did.
    required Object? error,

    /// What was written is saved: nothing is left to do.
    required bool saved,
  }) = _NoteEditingData;

  static const NoteEditingData empty = NoteEditingData(note: null, error: null, saved: false);
}

/// States of [NoteEditingBloc].
@freezed
sealed class NoteEditingState with _$NoteEditingState {
  /// Nothing is running.
  const factory NoteEditingState.idle({required NoteEditingData data}) = NoteEditing$IdleState;

  /// The note is being read or saved.
  const factory NoteEditingState.processing({required NoteEditingData data}) =
      NoteEditing$ProcessingState;

  /// The note is read or saved.
  const factory NoteEditingState.successful({required NoteEditingData data}) =
      NoteEditing$SuccessfulState;

  /// The note could not be read or saved.
  const factory NoteEditingState.error({required NoteEditingData data, required Object error}) =
      NoteEditing$ErrorState;
}

/// The note about one sentence, being written.
final class NoteEditingBloc extends Bloc<NoteEditingEvent, NoteEditingState> {
  /// With an [id] it is that note.
  NoteEditingBloc({
    required this._repository,
    required this._bookId,
    required this._sentence,
    this._id,
  }) : super(const NoteEditingState.idle(data: NoteEditingData.empty)) {
    on<NoteEditingEvent>(
      (event, emit) => switch (event) {
        final _NoteEditing$LoadEvent event => _noteEditing$LoadEvent(event, emit),
        final _NoteEditing$SaveEvent event => _noteEditing$SaveEvent(event, emit),
      },
      transformer: droppable(),
    );
  }

  final INoteEditingRepository _repository;
  final int _bookId;
  final int _sentence;
  final int? _id;

  /// Reads the note.
  Future<void> _noteEditing$LoadEvent(
    _NoteEditing$LoadEvent event,
    Emitter<NoteEditingState> emit,
  ) async {
    try {
      emit(NoteEditingState.processing(data: state.data.copyWith(error: null)));
      final note = await _repository.load(id: _id, bookId: _bookId, sentence: _sentence);
      emit(NoteEditingState.successful(data: state.data.copyWith(note: note)));
    } on Object catch (error, stackTrace) {
      addError(error, stackTrace);
      emit(
        NoteEditingState.error(
          data: state.data.copyWith(error: error),
          error: error,
        ),
      );
    } finally {
      emit(NoteEditingState.idle(data: state.data));
    }
  }

  /// Saves the note.
  Future<void> _noteEditing$SaveEvent(
    _NoteEditing$SaveEvent event,
    Emitter<NoteEditingState> emit,
  ) async {
    final note = state.data.note;
    if (note == null || state.data.saved) return;
    try {
      emit(NoteEditingState.processing(data: state.data.copyWith(error: null)));
      await _repository.save(
        id: note.id,
        bookId: _bookId,
        sentence: _sentence,
        content: event.content,
      );
      emit(NoteEditingState.successful(data: state.data.copyWith(saved: true)));
    } on Object catch (error, stackTrace) {
      addError(error, stackTrace);
      emit(
        NoteEditingState.error(
          data: state.data.copyWith(error: error),
          error: error,
        ),
      );
    } finally {
      emit(NoteEditingState.idle(data: state.data));
    }
  }
}
