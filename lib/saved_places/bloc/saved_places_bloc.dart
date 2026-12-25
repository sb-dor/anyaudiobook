import 'dart:async';

import 'package:anyaudiobook/saved_places/data/saved_places_repository.dart';
import 'package:anyaudiobook/saved_places/models/saved_place.dart';
import 'package:bloc/bloc.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'saved_places_bloc.freezed.dart';

/// Events of [SavedPlacesBloc].
@freezed
sealed class SavedPlacesEvent with _$SavedPlacesEvent {
  /// Follows the places of the book, anew after a failure.
  const factory SavedPlacesEvent.load() = _SavedPlaces$LoadEvent;

  /// Marks a sentence, or takes its mark away.
  const factory SavedPlacesEvent.toggle(int sentence) = _SavedPlaces$ToggleEvent;

  /// The listener had time to read that a mark was not changed.
  const factory SavedPlacesEvent.messageRead() = _SavedPlaces$MessageReadEvent;

  /// The places have changed.
  const factory SavedPlacesEvent.placesRead(List<SavedPlace> places) = _SavedPlaces$PlacesReadEvent;

  /// The places could not be read.
  const factory SavedPlacesEvent.failed(Object error, StackTrace stackTrace) =
      _SavedPlaces$FailedEvent;
}

/// The saved places of the book.
@freezed
sealed class SavedPlacesData with _$SavedPlacesData {
  const factory SavedPlacesData({
    /// In the order of the book; `null` until the first answer.
    required List<SavedPlace>? places,

    /// Why the places could not be read.
    required Object? error,

    /// The sentences whose mark is being changed, until [places] show it: another change of one would
    /// undo what the listener does not see yet.
    required Set<int> changing,

    /// Whether the last mark could be neither made nor taken away.
    required bool notChanged,
  }) = _SavedPlacesData;

  const SavedPlacesData._();

  static const SavedPlacesData empty = SavedPlacesData(
    places: null,
    error: null,
    changing: <int>{},
    notChanged: false,
  );

  /// Whether [sentence] is marked; `null` until that is known.
  bool? isSaved(int sentence) => places?.any((place) => place.sentence == sentence);

  /// With the [places] of now: the changes that they show are over.
  SavedPlacesData withPlaces(List<SavedPlace> places) {
    final data = copyWith(places: places, error: null);
    return data.copyWith(
      changing: <int>{
        for (final sentence in changing)
          if (data.isSaved(sentence) == isSaved(sentence)) sentence,
      },
    );
  }
}

/// States of [SavedPlacesBloc].
@freezed
sealed class SavedPlacesState with _$SavedPlacesState {
  /// Nothing is running.
  const factory SavedPlacesState.idle({required SavedPlacesData data}) = SavedPlaces$IdleState;

  /// The places are being asked for, or a mark is being changed.
  const factory SavedPlacesState.processing({required SavedPlacesData data}) =
      SavedPlaces$ProcessingState;

  /// The places have come, or a mark is changed.
  const factory SavedPlacesState.successful({required SavedPlacesData data}) =
      SavedPlaces$SuccessfulState;

  /// The places could not be read, or a mark not changed.
  const factory SavedPlacesState.error({required SavedPlacesData data, required Object error}) =
      SavedPlaces$ErrorState;
}

/// The saved places of one book, kept up to date.
final class SavedPlacesBloc extends Bloc<SavedPlacesEvent, SavedPlacesState> {
  SavedPlacesBloc({required this._repository, required this.bookId})
    : super(const SavedPlacesState.idle(data: SavedPlacesData.empty)) {
    on<SavedPlacesEvent>(
      (event, emit) => switch (event) {
        final _SavedPlaces$LoadEvent event => _savedPlaces$LoadEvent(event, emit),
        final _SavedPlaces$ToggleEvent event => _savedPlaces$ToggleEvent(event, emit),
        final _SavedPlaces$MessageReadEvent event => _savedPlaces$MessageReadEvent(event, emit),
        final _SavedPlaces$PlacesReadEvent event => _savedPlaces$PlacesReadEvent(event, emit),
        final _SavedPlaces$FailedEvent event => _savedPlaces$FailedEvent(event, emit),
      },
    );
  }

  final ISavedPlacesRepository _repository;

  /// The book the places are in.
  final int bookId;

  StreamSubscription<List<SavedPlace>>? _places;

  /// Subscribes to the places; they come as events.
  Future<void> _savedPlaces$LoadEvent(
    _SavedPlaces$LoadEvent event,
    Emitter<SavedPlacesState> emit,
  ) async {
    await _places?.cancel();
    emit(SavedPlacesState.processing(data: state.data.copyWith(error: null)));
    _places = _repository
        .watch(bookId)
        .listen(
          (places) => add(SavedPlacesEvent.placesRead(places)),
          onError: (Object error, StackTrace stackTrace) =>
              add(SavedPlacesEvent.failed(error, stackTrace)),
        );
  }

  /// Changes the mark, unless that is being done; what is saved then comes by itself.
  Future<void> _savedPlaces$ToggleEvent(
    _SavedPlaces$ToggleEvent event,
    Emitter<SavedPlacesState> emit,
  ) async {
    final sentence = event.sentence;
    final changing = state.data.changing;
    if (changing.contains(sentence)) return;
    try {
      emit(
        SavedPlacesState.processing(
          data: state.data.copyWith(changing: <int>{...changing, sentence}, notChanged: false),
        ),
      );
      await _repository.toggle(bookId, sentence);
      emit(SavedPlacesState.successful(data: state.data));
    } on Object catch (error, stackTrace) {
      addError(error, stackTrace);
      emit(
        SavedPlacesState.error(
          data: state.data.copyWith(changing: changing, notChanged: true),
          error: error,
        ),
      );
    } finally {
      emit(SavedPlacesState.idle(data: state.data));
    }
  }

  /// Takes the message away.
  Future<void> _savedPlaces$MessageReadEvent(
    _SavedPlaces$MessageReadEvent event,
    Emitter<SavedPlacesState> emit,
  ) async {
    emit(SavedPlacesState.idle(data: state.data.copyWith(notChanged: false)));
  }

  /// Takes the places as they are now.
  Future<void> _savedPlaces$PlacesReadEvent(
    _SavedPlaces$PlacesReadEvent event,
    Emitter<SavedPlacesState> emit,
  ) async {
    emit(SavedPlacesState.successful(data: state.data.withPlaces(event.places)));
    emit(SavedPlacesState.idle(data: state.data));
  }

  /// Keeps the places that are shown and the reason no newer ones came.
  Future<void> _savedPlaces$FailedEvent(
    _SavedPlaces$FailedEvent event,
    Emitter<SavedPlacesState> emit,
  ) async {
    addError(event.error, event.stackTrace);
    emit(
      SavedPlacesState.error(
        // No places will show a change that is over.
        data: state.data.copyWith(error: event.error, changing: const <int>{}),
        error: event.error,
      ),
    );
    emit(SavedPlacesState.idle(data: state.data));
  }

  @override
  Future<void> close() async {
    await _places?.cancel();
    return super.close();
  }
}
