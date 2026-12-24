import 'package:anyaudiobook/book_details/bloc/book_details_bloc.dart';
import 'package:anyaudiobook/book_details/data/book_details_repository.dart';
import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:flutter_bloc/flutter_bloc.dart' show Bloc;
import 'package:flutter_test/flutter_test.dart';

import '../helpers/fake_book_details.dart';

void main() {
  late FakeBookDetailsRepository repository;
  late BookDetailsBloc bloc;

  setUp(() {
    final transformer = Bloc.transformer;
    Bloc.transformer = sequential<Object?>();
    addTearDown(() => Bloc.transformer = transformer);
    repository = FakeBookDetailsRepository();
    bloc = BookDetailsBloc(repository: repository, bookId: 2);
  });

  tearDown(() => bloc.close());

  Future<void> load() async {
    bloc.add(const BookDetailsEvent.load());
    await pumpEventQueue();
  }

  const save = BookDetailsEvent.save(title: 'Emma', author: null, language: 'ru', voice: 3);

  test('load gives the book', () async {
    final states = expectLater(
      bloc.stream,
      emitsInOrder(<Matcher>[
        isA<BookDetails$ProcessingState>(),
        isA<BookDetails$SuccessfulState>().having((s) => s.data.book?.id, 'book', 2),
        isA<BookDetails$IdleState>(),
      ]),
    );
    await load();
    await states;
  });

  test('a load that fails keeps its error in the data, and a second load clears it', () async {
    repository.loadFailure = Exception('database');
    await load();
    expect(bloc.state.data.error, isNotNull);
    expect(bloc.state.data.book, isNull);
    expect(bloc.state.data.gone, isFalse);

    repository.loadFailure = null;
    await load();
    expect(bloc.state.data.error, isNull);
    expect(bloc.state.data.book, isNotNull);
  });

  test('a book that is gone is said to be gone, not to have failed', () async {
    repository.book = null;
    await load();

    expect(bloc.state.data.gone, isTrue);
    expect(bloc.state.data.error, isNull);
  });

  test('save stores what was settled on, once, and says so', () async {
    await load();

    bloc
      ..add(save)
      ..add(save);
    await pumpEventQueue();

    expect(repository.saved, [(id: 2, title: 'Emma', author: null, language: 'ru', voice: 3)]);
    expect(bloc.state.data.saved, isTrue);
  });

  test('a save that fails keeps the book, and can be tried again', () async {
    await load();
    repository.saveFailure = Exception('full');
    bloc.add(save);
    await pumpEventQueue();
    expect(bloc.state.data.error, isNotNull);
    expect(bloc.state.data.book, isNotNull);
    expect(bloc.state.data.saved, isFalse);

    repository.saveFailure = null;
    bloc.add(save);
    await pumpEventQueue();
    expect(bloc.state.data.error, isNull);
    expect(bloc.state.data.saved, isTrue);
  });

  test('a book deleted before the save is gone', () async {
    await load();
    repository.saveFailure = const BookNotFoundException();

    bloc.add(save);
    await pumpEventQueue();

    expect(bloc.state.data.gone, isTrue);
    expect(bloc.state.data.saved, isFalse);
  });
}
