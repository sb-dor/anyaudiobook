import 'package:anyaudiobook/book_deletion/bloc/book_deletion_bloc.dart';
import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:flutter_bloc/flutter_bloc.dart' show Bloc;
import 'package:flutter_test/flutter_test.dart';

import '../helpers/fake_book_deletion.dart';

void main() {
  late FakeBookDeletionRepository repository;
  late BookDeletionBloc bloc;

  setUp(() {
    final transformer = Bloc.transformer;
    Bloc.transformer = sequential<Object?>();
    addTearDown(() => Bloc.transformer = transformer);
    repository = FakeBookDeletionRepository(notes: 5, savedPlaces: 1);
    bloc = BookDeletionBloc(repository: repository, bookId: 2);
  });

  tearDown(() => bloc.close());

  Future<void> add(BookDeletionEvent event) async {
    bloc.add(event);
    await pumpEventQueue();
  }

  test('load tells what goes with the book', () async {
    await add(const BookDeletionEvent.load());

    expect(bloc.state.data.losses, (notes: 5, savedPlaces: 1));
    expect(bloc.state, isA<BookDeletion$IdleState>());
  });

  test('a load that fails can be tried again', () async {
    repository.lossesFailure = Exception('database');
    await add(const BookDeletionEvent.load());
    expect(bloc.state.data.error, isNotNull);
    expect(bloc.state.data.losses, isNull);

    repository.lossesFailure = null;
    await add(const BookDeletionEvent.load());
    expect(bloc.state.data.error, isNull);
    expect(bloc.state.data.losses, isNotNull);
  });

  test('delete deletes once, also when asked twice', () async {
    await add(const BookDeletionEvent.load());

    bloc
      ..add(const BookDeletionEvent.delete())
      ..add(const BookDeletionEvent.delete());
    await pumpEventQueue();

    expect(repository.deleted, [2]);
    expect(bloc.state.data.deleted, isTrue);
  });

  test('a deletion that fails says so, and the book is not deleted', () async {
    await add(const BookDeletionEvent.load());
    repository.deleteFailure = Exception('full');
    final states = expectLater(
      bloc.stream,
      emitsInOrder(<Matcher>[
        isA<BookDeletion$ProcessingState>(),
        isA<BookDeletion$ErrorState>(),
        isA<BookDeletion$IdleState>().having((s) => s.data.error, 'error', isNotNull),
      ]),
    );

    await add(const BookDeletionEvent.delete());
    await states;

    expect(bloc.state.data.deleted, isFalse);
    expect(bloc.state.data.losses, isNotNull);
  });
}
