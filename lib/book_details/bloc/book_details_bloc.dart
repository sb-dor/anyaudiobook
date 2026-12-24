import 'package:anyaudiobook/book_details/data/book_details_repository.dart';
import 'package:anyaudiobook/book_details/models/book_details.dart';
import 'package:bloc/bloc.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'book_details_bloc.freezed.dart';

/// Events of [BookDetailsBloc].
@freezed
sealed class BookDetailsEvent with _$BookDetailsEvent {
  /// Reads the book, anew after a failure.
  const factory BookDetailsEvent.load() = _BookDetails$LoadEvent;

  /// Stores what the user settled on.
  const factory BookDetailsEvent.save({
    required String title,
    required String? author,
    required String language,
    required int? voice,
  }) = _BookDetails$SaveEvent;
}

/// What the details of a book show.
@freezed
sealed class BookDetailsData with _$BookDetailsData {
  const factory BookDetailsData({
    /// `null` until read.
    required BookDetails? book,

    /// Why the last load or save failed; without a [book] it is the load that did.
    required Object? error,

    /// The book is no longer in the library.
    required bool gone,

    /// The changes are stored.
    required bool saved,
  }) = _BookDetailsData;

  static const BookDetailsData empty = BookDetailsData(
    book: null,
    error: null,
    gone: false,
    saved: false,
  );
}

/// States of [BookDetailsBloc].
@freezed
sealed class BookDetailsState with _$BookDetailsState {
  /// Nothing is running.
  const factory BookDetailsState.idle({required BookDetailsData data}) = BookDetails$IdleState;

  /// The book is being read or stored.
  const factory BookDetailsState.processing({required BookDetailsData data}) =
      BookDetails$ProcessingState;

  /// The book has been read or stored.
  const factory BookDetailsState.successful({required BookDetailsData data}) =
      BookDetails$SuccessfulState;

  /// The book could not be read or stored.
  const factory BookDetailsState.error({required BookDetailsData data, required Object error}) =
      BookDetails$ErrorState;
}

/// The details of one book: reads it and stores its changes.
final class BookDetailsBloc extends Bloc<BookDetailsEvent, BookDetailsState> {
  BookDetailsBloc({required this._repository, required this._bookId})
    : super(const BookDetailsState.idle(data: BookDetailsData.empty)) {
    on<BookDetailsEvent>(
      (event, emit) => switch (event) {
        final _BookDetails$LoadEvent event => _bookDetails$LoadEvent(event, emit),
        final _BookDetails$SaveEvent event => _bookDetails$SaveEvent(event, emit),
      },
    );
  }

  final IBookDetailsRepository _repository;
  final int _bookId;

  /// Reads the book.
  Future<void> _bookDetails$LoadEvent(
    _BookDetails$LoadEvent event,
    Emitter<BookDetailsState> emit,
  ) async {
    try {
      emit(BookDetailsState.processing(data: state.data.copyWith(error: null)));
      final book = await _repository.load(_bookId);
      emit(BookDetailsState.successful(data: state.data.copyWith(book: book)));
    } on BookNotFoundException {
      emit(BookDetailsState.successful(data: state.data.copyWith(gone: true)));
    } on Object catch (error, stackTrace) {
      addError(error, stackTrace);
      emit(
        BookDetailsState.error(
          data: state.data.copyWith(error: error),
          error: error,
        ),
      );
    } finally {
      emit(BookDetailsState.idle(data: state.data));
    }
  }

  /// Stores the changes.
  Future<void> _bookDetails$SaveEvent(
    _BookDetails$SaveEvent event,
    Emitter<BookDetailsState> emit,
  ) async {
    // Two taps in one frame: the second finds it done.
    if (state.data.saved) return;
    try {
      emit(BookDetailsState.processing(data: state.data.copyWith(error: null)));
      await _repository.save(
        _bookId,
        title: event.title,
        author: event.author,
        language: event.language,
        voice: event.voice,
      );
      final book = state.data.book?.withChanges(
        title: event.title,
        author: event.author,
        language: event.language,
        voice: event.voice,
      );
      emit(BookDetailsState.successful(data: state.data.copyWith(book: book, saved: true)));
    } on BookNotFoundException {
      emit(BookDetailsState.successful(data: state.data.copyWith(gone: true)));
    } on Object catch (error, stackTrace) {
      addError(error, stackTrace);
      emit(
        BookDetailsState.error(
          data: state.data.copyWith(error: error),
          error: error,
        ),
      );
    } finally {
      emit(BookDetailsState.idle(data: state.data));
    }
  }
}
