import 'package:anyaudiobook/saved_places/bloc/saved_places_bloc.dart';
import 'package:flutter_test/flutter_test.dart';

import '../helpers/fake_saved_places.dart';

void main() {
  late FakeSavedPlacesRepository repository;
  late SavedPlacesBloc bloc;

  setUp(() {
    repository = FakeSavedPlacesRepository([5]);
    bloc = SavedPlacesBloc(repository: repository, bookId: 1);
  });

  tearDown(() => bloc.close());

  Future<void> send(SavedPlacesEvent event) async {
    bloc.add(event);
    await pumpEventQueue();
  }

  List<int>? sentences() => bloc.state.data.places?.map((place) => place.sentence).toList();

  test('nothing is known before the first load, and no sentence is told to be saved', () {
    expect(bloc.state.data.places, isNull);
    expect(bloc.state.data.isSaved(5), isNull);
  });

  test('load gives the places and every later change of them', () async {
    await send(const SavedPlacesEvent.load());
    expect(sentences(), <int>[5]);
    expect(bloc.state.data.isSaved(5), isTrue);
    expect(bloc.state.data.isSaved(6), isFalse);

    await send(const SavedPlacesEvent.toggle(2));
    expect(sentences(), <int>[2, 5]);
    await send(const SavedPlacesEvent.toggle(5));
    expect(sentences(), <int>[2]);
    expect(repository.toggled, <String>['1: 2', '1: 5']);
    expect(bloc.state, isA<SavedPlaces$IdleState>());
  });

  test('a mark that could not be changed is told until the next try', () async {
    await send(const SavedPlacesEvent.load());
    repository.failure = Exception('disk');
    final states = expectLater(
      bloc.stream,
      emitsInOrder(<Matcher>[
        isA<SavedPlaces$ProcessingState>(),
        isA<SavedPlaces$ErrorState>().having((state) => state.data.notChanged, 'told', isTrue),
        isA<SavedPlaces$IdleState>().having((state) => state.data.notChanged, 'told', isTrue),
      ]),
    );
    bloc.add(const SavedPlacesEvent.toggle(2));
    await states;
    expect(sentences(), <int>[5]);

    repository.failure = null;
    await send(const SavedPlacesEvent.toggle(2));
    expect(bloc.state.data.notChanged, isFalse);
    expect(sentences(), <int>[2, 5]);
  });

  test('places that could not be read are told in the data, and a second load clears it', () async {
    repository.watchFailure = Exception('database');
    await send(const SavedPlacesEvent.load());
    expect(bloc.state.data.error, isNotNull);
    expect(bloc.state.data.places, isNull);

    repository.watchFailure = null;
    await send(const SavedPlacesEvent.load());
    expect(bloc.state.data.error, isNull);
    expect(sentences(), <int>[5]);
  });

  test('close stops listening', () async {
    await send(const SavedPlacesEvent.load());
    expect(repository.isListenedTo, isTrue);
    await bloc.close();
    expect(repository.isListenedTo, isFalse);
  });
}
