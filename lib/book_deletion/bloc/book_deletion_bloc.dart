import 'package:anyaudiobook/book_deletion/data/book_deletion_repository.dart';
import 'package:bloc/bloc.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'book_deletion_bloc.freezed.dart';

/// Events of [BookDeletionBloc].
@freezed
sealed class BookDeletionEvent with _$BookDeletionEvent {
  /// Counts what goes with the book, anew after a failure.
  const factory BookDeletionEvent.load() = _BookDeletion$LoadEvent;

  /// Deletes the book.
  const factory BookDeletionEvent.delete() = _BookDeletion$DeleteEvent;
}

/// What the question before a deletion shows.
@freezed
sealed class BookDeletionData with _$BookDeletionData {
  const factory BookDeletionData({
    /// `null` until counted.
    required BookLosses? losses,

    /// Why the last count or deletion failed; with [losses] it is the deletion that did.
    required Object? error,

    /// The book is deleted.
    required bool deleted,
  }) = _BookDeletionData;

  static const BookDeletionData empty = BookDeletionData(losses: null, error: null, deleted: false);
}

/// States of [BookDeletionBloc].
@freezed
sealed class BookDeletionState with _$BookDeletionState {
  /// Nothing is running.
  const factory BookDeletionState.idle({required BookDeletionData data}) = BookDeletion$IdleState;

  /// The losses are being counted, or the book deleted.
  const factory BookDeletionState.processing({required BookDeletionData data}) =
      BookDeletion$ProcessingState;

  /// The losses are counted, or the book is deleted.
  const factory BookDeletionState.successful({required BookDeletionData data}) =
      BookDeletion$SuccessfulState;

  /// The losses could not be counted, or the book not deleted.
  const factory BookDeletionState.error({required BookDeletionData data, required Object error}) =
      BookDeletion$ErrorState;
}

/// The deletion of one book.
final class BookDeletionBloc extends Bloc<BookDeletionEvent, BookDeletionState> {
  BookDeletionBloc({required this._repository, required this._bookId})
    : super(const BookDeletionState.idle(data: BookDeletionData.empty)) {
    on<BookDeletionEvent>(
      (event, emit) => switch (event) {
        final _BookDeletion$LoadEvent event => _bookDeletion$LoadEvent(event, emit),
        final _BookDeletion$DeleteEvent event => _bookDeletion$DeleteEvent(event, emit),
      },
    );
  }

  final IBookDeletionRepository _repository;
  final int _bookId;

  /// Counts what goes with the book.
  Future<void> _bookDeletion$LoadEvent(
    _BookDeletion$LoadEvent event,
    Emitter<BookDeletionState> emit,
  ) async {
    try {
      emit(BookDeletionState.processing(data: state.data.copyWith(error: null)));
      final losses = await _repository.losses(_bookId);
      emit(BookDeletionState.successful(data: state.data.copyWith(losses: losses)));
    } on Object catch (error, stackTrace) {
      addError(error, stackTrace);
      emit(
        BookDeletionState.error(
          data: state.data.copyWith(error: error),
          error: error,
        ),
      );
    } finally {
      emit(BookDeletionState.idle(data: state.data));
    }
  }

  /// Deletes the book.
  Future<void> _bookDeletion$DeleteEvent(
    _BookDeletion$DeleteEvent event,
    Emitter<BookDeletionState> emit,
  ) async {
    // Two taps in one frame: the second finds it done.
    if (state.data.deleted) return;
    try {
      emit(BookDeletionState.processing(data: state.data.copyWith(error: null)));
      await _repository.delete(_bookId);
      emit(BookDeletionState.successful(data: state.data.copyWith(deleted: true)));
    } on Object catch (error, stackTrace) {
      addError(error, stackTrace);
      emit(
        BookDeletionState.error(
          data: state.data.copyWith(error: error),
          error: error,
        ),
      );
    } finally {
      emit(BookDeletionState.idle(data: state.data));
    }
  }
}
