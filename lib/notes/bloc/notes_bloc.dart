import 'dart:async';

import 'package:anyaudiobook/notes/data/notes_repository.dart';
import 'package:anyaudiobook/notes/models/book_note.dart';
import 'package:bloc/bloc.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'notes_bloc.freezed.dart';

/// Events of [NotesBloc].
@freezed
sealed class NotesEvent with _$NotesEvent {
  /// Follows the notes, anew after a failure.
  const factory NotesEvent.load() = _Notes$LoadEvent;

  /// The notes have changed.
  const factory NotesEvent.notesRead(List<BookNote> notes) = _Notes$NotesReadEvent;

  /// The notes could not be read.
  const factory NotesEvent.failed(Object error, StackTrace stackTrace) = _Notes$FailedEvent;
}

/// The notes on show.
@freezed
sealed class NotesData with _$NotesData {
  const factory NotesData({
    /// By book, and in the order of each book; `null` until the first answer.
    required List<BookNote>? notes,

    /// Why the notes could not be read.
    required Object? error,
  }) = _NotesData;

  static const NotesData empty = NotesData(notes: null, error: null);
}

/// States of [NotesBloc].
@freezed
sealed class NotesState with _$NotesState {
  /// Nothing is running.
  const factory NotesState.idle({required NotesData data}) = Notes$IdleState;

  /// The notes are being asked for.
  const factory NotesState.processing({required NotesData data}) = Notes$ProcessingState;

  /// The notes have come.
  const factory NotesState.successful({required NotesData data}) = Notes$SuccessfulState;

  /// The notes could not be read.
  const factory NotesState.error({required NotesData data, required Object error}) =
      Notes$ErrorState;
}

/// The notes of one book, or of all, kept up to date.
final class NotesBloc extends Bloc<NotesEvent, NotesState> {
  /// Without a [bookId] the notes of all books.
  NotesBloc({required this._repository, this.bookId})
    : super(const NotesState.idle(data: NotesData.empty)) {
    on<NotesEvent>(
      (event, emit) => switch (event) {
        final _Notes$LoadEvent event => _notes$LoadEvent(event, emit),
        final _Notes$NotesReadEvent event => _notes$NotesReadEvent(event, emit),
        final _Notes$FailedEvent event => _notes$FailedEvent(event, emit),
      },
    );
  }

  final INotesRepository _repository;
  final int? bookId;

  StreamSubscription<List<BookNote>>? _notes;

  /// Subscribes to the notes; they come as events.
  Future<void> _notes$LoadEvent(_Notes$LoadEvent event, Emitter<NotesState> emit) async {
    await _notes?.cancel();
    emit(NotesState.processing(data: state.data.copyWith(error: null)));
    final notes = switch (bookId) {
      null => _repository.watchAll(),
      final bookId => _repository.watchBook(bookId),
    };
    _notes = notes.listen(
      (notes) => add(NotesEvent.notesRead(notes)),
      onError: (Object error, StackTrace stackTrace) => add(NotesEvent.failed(error, stackTrace)),
    );
  }

  /// Takes the notes as they are now.
  Future<void> _notes$NotesReadEvent(_Notes$NotesReadEvent event, Emitter<NotesState> emit) async {
    emit(NotesState.successful(data: NotesData(notes: event.notes, error: null)));
    emit(NotesState.idle(data: state.data));
  }

  /// Keeps the notes that are shown and the reason no newer ones came.
  Future<void> _notes$FailedEvent(_Notes$FailedEvent event, Emitter<NotesState> emit) async {
    addError(event.error, event.stackTrace);
    emit(
      NotesState.error(
        data: state.data.copyWith(error: event.error),
        error: event.error,
      ),
    );
    emit(NotesState.idle(data: state.data));
  }

  @override
  Future<void> close() async {
    await _notes?.cancel();
    return super.close();
  }
}
