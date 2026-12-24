import 'package:anyaudiobook/library/bloc/library_bloc.dart';
import 'package:flutter_test/flutter_test.dart';

import '../helpers/fake_library.dart';

void main() {
  late FakeLibraryRepository repository;
  late LibraryBloc bloc;

  setUp(() {
    repository = FakeLibraryRepository();
    bloc = LibraryBloc(repository: repository);
  });

  tearDown(() => bloc.close());

  Future<void> load() async {
    bloc.add(const LibraryEvent.load());
    await pumpEventQueue();
  }

  test('nothing is known before the first load', () {
    expect(bloc.state.data.books, isNull);
  });

  test('load gives the books and every later change of them', () async {
    repository.books = [libraryBook(1)];
    await load();
    expect(bloc.state.data.books, hasLength(1));

    repository.emit([libraryBook(2), libraryBook(1)]);
    await pumpEventQueue();

    expect(bloc.state.data.books!.map((book) => book.id), <int>[2, 1]);
    expect(bloc.state, isA<Library$IdleState>());
  });

  test('a failure of the stream stays in the data, and a second load clears it', () async {
    repository.failure = Exception('database');
    final states = expectLater(
      bloc.stream,
      emitsInOrder(<Matcher>[
        isA<Library$ProcessingState>(),
        isA<Library$ErrorState>().having((s) => s.data.error, 'error', isNotNull),
        isA<Library$IdleState>().having((s) => s.data.error, 'error', isNotNull),
      ]),
    );
    bloc.add(const LibraryEvent.load());
    await states;

    repository
      ..failure = null
      ..books = [libraryBook(1)];
    await load();

    expect(bloc.state.data.error, isNull);
    expect(bloc.state.data.books, hasLength(1));
    expect(repository.listeners, 1);
  });

  test('a closed bloc listens to nothing', () async {
    await load();
    await bloc.close();

    expect(repository.listeners, 0);
  });

  test('the next book takes the colour after the newest one', () async {
    await load();
    expect(bloc.state.data.nextColorIndex, 0);

    repository.emit([libraryBook(1, colorIndex: 4), libraryBook(2, colorIndex: 2)]);
    await pumpEventQueue();

    expect(bloc.state.data.nextColorIndex, 5);
  });
}
