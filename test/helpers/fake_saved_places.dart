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

  final Set<StreamController<List<SavedPlace>>> _watchers = <StreamController<List<SavedPlace>>>{};

  final Map<int, SavedPlace> places;

  /// What was asked for, in order: `1: 5`.
  final List<String> toggled = <String>[];

  /// Fails every change while set.
  Exception? failure;

  /// Holds every change back until it is completed, while set.
  Completer<void>? gate;

  /// Fails every look at the places while set.
  Exception? watchFailure;

  bool get isListenedTo => _watchers.isNotEmpty;

  List<SavedPlace> get _sorted =>
      places.values.toList()..sort((a, b) => a.sentence.compareTo(b.sentence));

  @override
  Stream<List<SavedPlace>> watch(int bookId) {
    final controller = StreamController<List<SavedPlace>>();
    controller
      ..onListen = () {
        _watchers.add(controller);
        if (watchFailure case final Exception failure) {
          controller.addError(failure);
        } else {
          controller.add(_sorted);
        }
      }
      // Async, so that the future of a cancel belongs to the zone of the test, which runs it.
      ..onCancel = () async {
        _watchers.remove(controller);
        unawaited(controller.close());
      };
    return controller.stream;
  }

  @override
  Future<void> toggle(int bookId, int sentence) async {
    toggled.add('$bookId: $sentence');
    await gate?.future;
    if (failure case final Exception failure) throw failure;
    if (places.remove(sentence) == null) places[sentence] = savedPlace(sentence);
    for (final watcher in _watchers) {
      watcher.add(_sorted);
    }
  }
}
