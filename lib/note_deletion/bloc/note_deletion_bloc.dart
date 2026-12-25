import 'package:anyaudiobook/note_deletion/data/note_deletion_repository.dart';
import 'package:bloc/bloc.dart';
import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'note_deletion_bloc.freezed.dart';

/// Events of [NoteDeletionBloc].
@freezed
sealed class NoteDeletionEvent with _$NoteDeletionEvent {
  /// Deletes the note.
  const factory NoteDeletionEvent.delete() = _NoteDeletion$DeleteEvent;
}

/// How far the deletion is.
@freezed
sealed class NoteDeletionData with _$NoteDeletionData {
  const factory NoteDeletionData({
    /// Whether the last try failed.
    required bool failed,

    /// The note is deleted.
    required bool deleted,
  }) = _NoteDeletionData;

  static const NoteDeletionData empty = NoteDeletionData(failed: false, deleted: false);
}

/// States of [NoteDeletionBloc].
@freezed
sealed class NoteDeletionState with _$NoteDeletionState {
  /// Nothing is running.
  const factory NoteDeletionState.idle({required NoteDeletionData data}) = NoteDeletion$IdleState;

  /// The note is being deleted.
  const factory NoteDeletionState.processing({required NoteDeletionData data}) =
      NoteDeletion$ProcessingState;

  /// The note is deleted.
  const factory NoteDeletionState.successful({required NoteDeletionData data}) =
      NoteDeletion$SuccessfulState;

  /// The note could not be deleted.
  const factory NoteDeletionState.error({required NoteDeletionData data, required Object error}) =
      NoteDeletion$ErrorState;
}

/// The deletion of one note.
final class NoteDeletionBloc extends Bloc<NoteDeletionEvent, NoteDeletionState> {
  NoteDeletionBloc({required this._repository, required this._noteId})
    : super(const NoteDeletionState.idle(data: NoteDeletionData.empty)) {
    on<NoteDeletionEvent>(
      (event, emit) => switch (event) {
        final _NoteDeletion$DeleteEvent event => _noteDeletion$DeleteEvent(event, emit),
      },
      transformer: droppable(),
    );
  }

  final INoteDeletionRepository _repository;
  final int _noteId;

  /// Deletes the note.
  Future<void> _noteDeletion$DeleteEvent(
    _NoteDeletion$DeleteEvent event,
    Emitter<NoteDeletionState> emit,
  ) async {
    if (state.data.deleted) return;
    try {
      emit(NoteDeletionState.processing(data: state.data.copyWith(failed: false)));
      await _repository.delete(_noteId);
      emit(NoteDeletionState.successful(data: state.data.copyWith(deleted: true)));
    } on Object catch (error, stackTrace) {
      addError(error, stackTrace);
      emit(NoteDeletionState.error(data: state.data.copyWith(failed: true), error: error));
    } finally {
      emit(NoteDeletionState.idle(data: state.data));
    }
  }
}
