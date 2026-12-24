import 'dart:async';

import 'package:anyaudiobook/book_adding/data/book_adding_repository.dart';
import 'package:anyaudiobook/book_adding/data/book_file_picker.dart';
import 'package:anyaudiobook/book_adding/models/book_adding_progress.dart';
import 'package:anyaudiobook/book_adding/models/picked_book.dart';
import 'package:anyaudiobook/book_adding/models/prepared_book.dart';
import 'package:bloc/bloc.dart';
import 'package:book_reader/book_reader.dart';
import 'package:database/database.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'book_adding_bloc.freezed.dart';

/// Events of [BookAddingBloc].
@freezed
sealed class BookAddingEvent with _$BookAddingEvent {
  /// Lets the user choose a file and starts to read it.
  const factory BookAddingEvent.pick() = _BookAdding$PickEvent;

  /// Stops the reading; nothing is added.
  const factory BookAddingEvent.cancel() = _BookAdding$CancelEvent;

  /// Adds the book that was read to the library.
  const factory BookAddingEvent.save({
    required String title,
    required String? author,
    required String language,
    required int? voice,
  }) = _BookAdding$SaveEvent;

  /// The picker asked for the reading numbered [reading] copies the chosen file.
  const factory BookAddingEvent.copying(int reading) = _BookAdding$CopyingEvent;

  /// The picker asked for the reading numbered [reading] has answered with the chosen file;
  /// `null` when it was closed.
  const factory BookAddingEvent.picked(int reading, PickedBook? file) = _BookAdding$PickedEvent;

  /// That picker failed instead.
  const factory BookAddingEvent.pickFailed(int reading, Object error, StackTrace stackTrace) =
      _BookAdding$PickFailedEvent;

  /// The reading numbered [reading] has something to tell.
  const factory BookAddingEvent.progressed(int reading, BookAddingProgress progress) =
      _BookAdding$ProgressedEvent;

  /// The reading numbered [reading] failed.
  const factory BookAddingEvent.failed(int reading, Object error, StackTrace stackTrace) =
      _BookAdding$FailedEvent;
}

/// What is known of the book being added.
@freezed
sealed class BookAddingData with _$BookAddingData {
  const factory BookAddingData({
    /// The name of the chosen file.
    String? fileName,

    /// Pages of a PDF read so far.
    @Default(0) int done,

    /// The pages of a PDF; `null` when there is no telling how much is left.
    int? total,

    /// The book, once read.
    PreparedBook? book,

    /// The book in the library: the one saved, or the one that was there.
    int? addedId,

    /// Whether the chosen file was in the library already.
    @Default(false) bool alreadyAdded,

    /// Whether the copy of the chosen file ended with nothing: there is nothing to show.
    @Default(false) bool abandoned,

    /// Why the file could not be read or saved.
    Object? error,
  }) = _BookAddingData;

  const BookAddingData._();

  static const BookAddingData empty = BookAddingData();

  /// Whether it failed because the device's storage is full.
  bool get noSpace => switch (error) {
    BookPickException(errorType: 'no_space') => true,
    // SQLite's code for a full disk.
    DatabaseException(resultCode: 13) => true,
    _ => false,
  };

  /// What is wrong with the file; `null` when the fault is not the file's.
  BookProblem? get problem => switch (error) {
    BookProblemException(:final problem) => problem,
    _ => null,
  };
}

/// States of [BookAddingBloc].
@freezed
sealed class BookAddingState with _$BookAddingState {
  /// Nothing is running.
  const factory BookAddingState.idle({required BookAddingData data}) = BookAdding$IdleState;

  /// A file is being read, or the book saved.
  const factory BookAddingState.processing({required BookAddingData data}) =
      BookAdding$ProcessingState;

  /// The book is read, saved, or found in the library.
  const factory BookAddingState.successful({required BookAddingData data}) =
      BookAdding$SuccessfulState;

  /// The file could not be read or the book saved.
  const factory BookAddingState.error({required BookAddingData data, required Object error}) =
      BookAdding$ErrorState;
}

/// One book on its way from a file to the library.
///
/// The queue of the app runs one event at a time, so no handler waits for the picker or for a
/// reading: what they tell comes back as events, and a cancel, or a second tap that has to be
/// ignored, gets its turn between them.
final class BookAddingBloc extends Bloc<BookAddingEvent, BookAddingState> {
  BookAddingBloc({required this._repository, required this._picker})
    : super(const BookAddingState.idle(data: BookAddingData.empty)) {
    on<BookAddingEvent>(
      (event, emit) => switch (event) {
        final _BookAdding$PickEvent event => _bookAdding$PickEvent(event, emit),
        final _BookAdding$CopyingEvent event => _bookAdding$CopyingEvent(event, emit),
        final _BookAdding$PickedEvent event => _bookAdding$PickedEvent(event, emit),
        final _BookAdding$PickFailedEvent event => _bookAdding$PickFailedEvent(event, emit),
        final _BookAdding$CancelEvent event => _bookAdding$CancelEvent(event, emit),
        final _BookAdding$SaveEvent event => _bookAdding$SaveEvent(event, emit),
        final _BookAdding$ProgressedEvent event => _bookAdding$ProgressedEvent(event, emit),
        final _BookAdding$FailedEvent event => _bookAdding$FailedEvent(event, emit),
      },
    );
  }

  final IBookAddingRepository _repository;
  final IBookFilePicker _picker;

  // Cancelled in _stopReading.
  // ignore: cancel_subscriptions
  StreamSubscription<BookAddingProgress>? _reading;

  /// The number of the reading whose events count: those of a stopped one may still be queued.
  int _number = 0;

  PickedBook? _file;

  /// The number of the pick whose answer has not been taken yet.
  int? _pick;

  Completer<void>? _pickAnswer;

  /// Completes once the picker that is up has been answered; `null` while none is up.
  Future<void>? get pickAnswer => _pickAnswer?.future;

  /// Whether that pick has told that it copies.
  bool _copying = false;

  /// Opens the picker, once: nothing happens while it is up or while a file is being read.
  void _bookAdding$PickEvent(_BookAdding$PickEvent event, Emitter<BookAddingState> emit) {
    if (_pick != null || _reading != null) return;
    final number = _pick = ++_number;
    _pickAnswer = Completer<void>();
    unawaited(_openPicker(number));
  }

  /// Brings the answer of the picker back as an event.
  Future<void> _openPicker(int number) async {
    final PickedBook? file;
    try {
      file = await _picker.pick(
        onCopying: () {
          // The page was left while the picker was up: nobody would see the copy or could stop it.
          if (isClosed) {
            unawaited(_picker.cancel());
          } else {
            add(BookAddingEvent.copying(number));
          }
        },
      );
    } on Object catch (error, stackTrace) {
      if (!isClosed) add(BookAddingEvent.pickFailed(number, error, stackTrace));
      return;
    }
    // The page was left, or the adding cancelled, while the picker was up: not wanted.
    if (isClosed || number != _number) {
      if (file != null) await _picker.discard(file);
      if (!isClosed) add(BookAddingEvent.picked(number, null));
      return;
    }
    // Kept from now on, so that a cancel or a close before the event removes the copy.
    _file = file;
    add(BookAddingEvent.picked(number, file));
  }

  void _bookAdding$CopyingEvent(_BookAdding$CopyingEvent event, Emitter<BookAddingState> emit) {
    if (event.reading != _number) return;
    _copying = true;
    emit(const BookAddingState.processing(data: BookAddingData.empty));
  }

  /// Takes the pick numbered [number] as answered.
  void _answered(int number) {
    if (_pick != number) return;
    _pick = null;
    _copying = false;
    _pickAnswer?.complete();
    _pickAnswer = null;
  }

  /// Starts to read the chosen file; a closed picker changes nothing.
  Future<void> _bookAdding$PickedEvent(
    _BookAdding$PickedEvent event,
    Emitter<BookAddingState> emit,
  ) async {
    final copied = _pick == event.reading && _copying;
    _answered(event.reading);
    final file = event.file;
    if (event.reading != _number) return;
    if (file == null) {
      // A closed picker changes nothing; a copy has a page, which has nothing left to show.
      if (copied) {
        emit(const BookAddingState.idle(data: BookAddingData(abandoned: true)));
      }
      return;
    }
    try {
      emit(BookAddingState.processing(data: BookAddingData(fileName: file.name)));
      final number = event.reading;
      _reading = _repository
          .prepare(file.path, fileName: file.name)
          .listen(
            (progress) => add(BookAddingEvent.progressed(number, progress)),
            onError: (Object error, StackTrace stackTrace) =>
                add(BookAddingEvent.failed(number, error, stackTrace)),
          );
    } on Object catch (error, stackTrace) {
      await _stopReading();
      _fail(error, stackTrace, emit);
    }
  }

  void _bookAdding$PickFailedEvent(
    _BookAdding$PickFailedEvent event,
    Emitter<BookAddingState> emit,
  ) {
    _answered(event.reading);
    if (event.reading != _number) return;
    _fail(event.error, event.stackTrace, emit);
  }

  /// The file could not be had or read: nothing is kept of it.
  void _fail(Object error, StackTrace stackTrace, Emitter<BookAddingState> emit) {
    addError(error, stackTrace);
    emit(
      BookAddingState.error(
        data: BookAddingData(fileName: state.data.fileName, error: error),
        error: error,
      ),
    );
    emit(BookAddingState.idle(data: state.data));
  }

  /// Stops the reading and forgets the file.
  Future<void> _bookAdding$CancelEvent(
    _BookAdding$CancelEvent event,
    Emitter<BookAddingState> emit,
  ) async {
    _number++;
    await _stopReading();
    emit(const BookAddingState.idle(data: BookAddingData.empty));
  }

  /// Takes what the reading told; it is over with the book, or with the one already there.
  Future<void> _bookAdding$ProgressedEvent(
    _BookAdding$ProgressedEvent event,
    Emitter<BookAddingState> emit,
  ) async {
    if (event.reading != _number || _reading == null) return;
    switch (event.progress) {
      case BookAddingReading(:final done, :final total):
        emit(
          BookAddingState.processing(
            data: state.data.copyWith(done: done, total: total),
          ),
        );
        return;
      case BookAddingReady(:final book):
        await _stopReading();
        emit(BookAddingState.successful(data: state.data.copyWith(book: book)));
      case BookAddingAlreadyAdded(:final bookId):
        await _stopReading();
        emit(
          BookAddingState.successful(
            data: state.data.copyWith(addedId: bookId, alreadyAdded: true),
          ),
        );
    }
    emit(BookAddingState.idle(data: state.data));
  }

  /// Ends a reading that failed.
  Future<void> _bookAdding$FailedEvent(
    _BookAdding$FailedEvent event,
    Emitter<BookAddingState> emit,
  ) async {
    if (event.reading != _number || _reading == null) return;
    await _stopReading();
    _fail(event.error, event.stackTrace, emit);
  }

  /// Saves the book once.
  Future<void> _bookAdding$SaveEvent(
    _BookAdding$SaveEvent event,
    Emitter<BookAddingState> emit,
  ) async {
    final book = state.data.book;
    if (book == null || state.data.addedId != null) return;
    try {
      emit(BookAddingState.processing(data: state.data.copyWith(error: null)));
      final id = await _repository.save(
        book,
        title: event.title,
        author: event.author,
        language: event.language,
        voice: event.voice,
      );
      emit(BookAddingState.successful(data: state.data.copyWith(addedId: id)));
    } on Object catch (error, stackTrace) {
      addError(error, stackTrace);
      emit(
        BookAddingState.error(
          data: state.data.copyWith(error: error),
          error: error,
        ),
      );
    } finally {
      emit(BookAddingState.idle(data: state.data));
    }
  }

  /// Cancels the copy or the reading, if one runs, and removes the copy of the file.
  Future<void> _stopReading() async {
    final copying = _copying;
    if (copying) {
      _copying = false;
      _pick = null;
      _pickAnswer?.complete();
      _pickAnswer = null;
    }
    final reading = _reading;
    final file = _file;
    _reading = null;
    _file = null;
    if (copying) await _picker.cancel();
    await reading?.cancel();
    if (file != null) await _picker.discard(file);
  }

  @override
  Future<void> close() async {
    await _stopReading();
    return super.close();
  }
}
