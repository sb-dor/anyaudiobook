import 'dart:async';

import 'package:anyaudiobook/saved_places/data/saved_places_repository.dart';
import 'package:anyaudiobook/saved_places/models/saved_place.dart';

/// A saved place of the books of `listeningBook`: four sentences to a chapter.
SavedPlace savedPlace(int sentence, {String? quote}) => SavedPlace(
  sentence: sentence,
  quote: quote ?? 'Sentence $sentence.',
  chapter: sentence ~/ 4 + 1,
  createdAt: DateTime(2026),
);

/// Saved places in memory, of one book for all.
class FakeSavedPlacesRepository implements ISavedPlacesRepository {
  FakeSavedPlacesRepository([Iterable<int> sentences = const <int>[]])
    : places = <int, SavedPlace>{for (final sentence in sentences) sentence: savedPlace(sentence)};

  final StreamController<void> _changes = StreamController<void>.broadcast(onCancel: () async {});

  final Map<int, SavedPlace> places;

  /// What was asked for, in order: `1: 5`.
  final List<String> toggled = <String>[];

  /// Fails every change while set.
  Exception? failure;

  /// Fails every look at the places while set.
  Exception? watchFailure;

  bool get isListenedTo => _changes.hasListener;

  List<SavedPlace> get _sorted =>
      places.values.toList()..sort((a, b) => a.sentence.compareTo(b.sentence));

  @override
  Stream<List<SavedPlace>> watch(int bookId) async* {
    if (watchFailure case final Exception failure) throw failure;
    yield _sorted;
    yield* _changes.stream.map((_) => _sorted);
  }

  @override
  Future<void> toggle(int bookId, int sentence) async {
    if (failure case final Exception failure) throw failure;
    toggled.add('$bookId: $sentence');
    if (places.remove(sentence) == null) places[sentence] = savedPlace(sentence);
    _changes.add(null);
  }
}
