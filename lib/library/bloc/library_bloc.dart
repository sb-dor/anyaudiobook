import 'dart:async';
import 'dart:math' as math;

import 'package:anyaudiobook/library/data/library_repository.dart';
import 'package:anyaudiobook/library/models/library_book.dart';
import 'package:bloc/bloc.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'library_bloc.freezed.dart';

/// Events of [LibraryBloc].
@freezed
sealed class LibraryEvent with _$LibraryEvent {
  /// Follows the books of the library, anew after a failure.
  const factory LibraryEvent.load() = _Library$LoadEvent;

  /// The library has changed.
  const factory LibraryEvent.booksRead(List<LibraryBook> books) = _Library$BooksReadEvent;

  /// The library could not be read.
  const factory LibraryEvent.failed(Object error, StackTrace stackTrace) = _Library$FailedEvent;
}

/// What the library screen shows.
@freezed
sealed class LibraryData with _$LibraryData {
  const factory LibraryData({
    /// `null` until the first answer.
    required List<LibraryBook>? books,

    /// Why the books could not be read.
    required Object? error,
  }) = _LibraryData;

  const LibraryData._();

  static const LibraryData empty = LibraryData(books: null, error: null);

  /// The cover colour the next added book is likely to get.
  int get nextColorIndex =>
      books?.fold<int>(0, (next, book) => math.max(next, book.colorIndex + 1)) ?? 0;
}

/// States of [LibraryBloc].
@freezed
sealed class LibraryState with _$LibraryState {
  /// Nothing is running.
  const factory LibraryState.idle({required LibraryData data}) = Library$IdleState;

  /// The books are being asked for.
  const factory LibraryState.processing({required LibraryData data}) = Library$ProcessingState;

  /// The books have come.
  const factory LibraryState.successful({required LibraryData data}) = Library$SuccessfulState;

  /// The books could not be read.
  const factory LibraryState.error({required LibraryData data, required Object error}) =
      Library$ErrorState;
}

/// The books of the library, kept up to date.
final class LibraryBloc extends Bloc<LibraryEvent, LibraryState> {
  LibraryBloc({required this._repository})
    : super(const LibraryState.idle(data: LibraryData.empty)) {
    on<LibraryEvent>(
      (event, emit) => switch (event) {
        final _Library$LoadEvent event => _library$LoadEvent(event, emit),
        final _Library$BooksReadEvent event => _library$BooksReadEvent(event, emit),
        final _Library$FailedEvent event => _library$FailedEvent(event, emit),
      },
    );
  }

  final ILibraryRepository _repository;

  StreamSubscription<List<LibraryBook>>? _books;

  /// Subscribes to the library; the books come as events.
  Future<void> _library$LoadEvent(_Library$LoadEvent event, Emitter<LibraryState> emit) async {
    await _books?.cancel();
    emit(LibraryState.processing(data: state.data.copyWith(error: null)));
    _books = _repository.watchBooks().listen(
      (books) => add(LibraryEvent.booksRead(books)),
      onError: (Object error, StackTrace stackTrace) => add(LibraryEvent.failed(error, stackTrace)),
    );
  }

  /// Takes the books as they are now.
  Future<void> _library$BooksReadEvent(
    _Library$BooksReadEvent event,
    Emitter<LibraryState> emit,
  ) async {
    emit(LibraryState.successful(data: LibraryData(books: event.books, error: null)));
    emit(LibraryState.idle(data: state.data));
  }

  /// Keeps the books that are shown and the reason no newer ones came.
  Future<void> _library$FailedEvent(_Library$FailedEvent event, Emitter<LibraryState> emit) async {
    addError(event.error, event.stackTrace);
    emit(
      LibraryState.error(
        data: state.data.copyWith(error: event.error),
        error: event.error,
      ),
    );
    emit(LibraryState.idle(data: state.data));
  }

  @override
  Future<void> close() async {
    await _books?.cancel();
    return super.close();
  }
}
