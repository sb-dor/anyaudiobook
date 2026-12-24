import 'dart:async';

import 'package:anyaudiobook/book_adding/bloc/book_adding_bloc.dart';
import 'package:anyaudiobook/book_adding/data/book_adding_repository.dart';
import 'package:anyaudiobook/book_adding/data/book_file_picker.dart';
import 'package:anyaudiobook/book_adding/models/book_adding_progress.dart';
import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:book_reader/book_reader.dart';
import 'package:database/database.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';

import '../helpers/fake_book_adding.dart';

const BookAddingEvent _save = BookAddingEvent.save(
  title: 'Dune',
  author: null,
  language: 'ru',
  voice: 4,
);

void main() {
  late FakeBookAddingRepository repository;
  late FakeBookFilePicker picker;
  late BookAddingBloc bloc;

  setUp(() {
    // The queue of the app: one event at a time.
    final transformer = Bloc.transformer;
    Bloc.transformer = sequential<Object?>();
    addTearDown(() => Bloc.transformer = transformer);
    repository = FakeBookAddingRepository();
    picker = FakeBookFilePicker();
    bloc = BookAddingBloc(repository: repository, picker: picker);
    addTearDown(bloc.close);
  });

  Future<void> add(BookAddingEvent event) async {
    bloc.add(event);
    await pumpEventQueue();
  }

  Future<void> tell(BookAddingProgress progress) async {
    repository.reading!.add(progress);
    await pumpEventQueue();
  }

  test('picking gives the pages read, then the prepared book', () async {
    final book = preparedBook();
    final states = expectLater(
      bloc.stream,
      emitsInOrder(<Matcher>[
        isA<BookAdding$ProcessingState>().having((s) => s.data.fileName, 'file', 'Dune.epub'),
        isA<BookAdding$ProcessingState>()
            .having((s) => s.data.done, 'done', 3)
            .having((s) => s.data.total, 'total', 10),
        isA<BookAdding$SuccessfulState>().having((s) => s.data.book, 'book', same(book)),
        isA<BookAdding$IdleState>().having((s) => s.data.book, 'book', same(book)),
      ]),
    );
    await add(const BookAddingEvent.pick());
    await tell(const BookAddingReading(done: 3, total: 10));
    await tell(BookAddingReady(book));
    await states;

    expect(repository.saved, isEmpty);
    expect(repository.ended, 1);
    expect(picker.discarded.single, same(picker.file));
  });

  test('a closed picker changes nothing', () async {
    picker.file = null;
    final states = <BookAddingState>[];
    bloc.stream.listen(states.add);

    await add(const BookAddingEvent.pick());

    expect(states, isEmpty);
    expect(repository.readings, 0);
  });

  for (final problem in BookProblem.values) {
    test('a file with $problem arrives as an error and in the data', () async {
      await add(const BookAddingEvent.pick());
      final states = expectLater(
        bloc.stream,
        emitsInOrder(<Matcher>[
          isA<BookAdding$ErrorState>()
              .having((s) => s.error, 'error', isA<BookProblemException>())
              .having((s) => s.data.problem, 'problem', problem),
          isA<BookAdding$IdleState>().having((s) => s.data.problem, 'problem', problem),
        ]),
      );
      repository.reading!.addError(BookProblemException(problem));
      await states;

      expect(repository.ended, 1);
      expect(picker.discarded, hasLength(1));
    });
  }

  test('a fault of the reading is an error without a problem', () async {
    await add(const BookAddingEvent.pick());
    repository.reading!.addError(const BookReadingException('StateError'));
    await pumpEventQueue();

    expect(bloc.state.data.error, isA<BookReadingException>());
    expect(bloc.state.data.problem, isNull);
  });

  test('a picker that fails is an error, and nothing is read', () async {
    picker.failure = const BookPickException('PlatformException');

    await add(const BookAddingEvent.pick());

    expect(bloc.state.data.error, isA<BookPickException>());
    expect(repository.readings, 0);
  });

  test('the same file again gives the book that is there', () async {
    await add(const BookAddingEvent.pick());

    await tell(const BookAddingAlreadyAdded(3));

    expect(bloc.state.data.addedId, 3);
    expect(bloc.state.data.alreadyAdded, isTrue);
    expect(repository.ended, 1);
    expect(picker.discarded, hasLength(1));
  });

  test('cancel stops the reading that runs, and saves nothing', () async {
    await add(const BookAddingEvent.pick());
    await tell(const BookAddingReading(done: 1, total: 10));

    await add(const BookAddingEvent.cancel());

    expect(repository.ended, 1);
    expect(bloc.state, isA<BookAdding$IdleState>());
    expect(bloc.state.data, BookAddingData.empty);
    expect(picker.discarded, hasLength(1));
    expect(repository.saved, isEmpty);
  });

  test('what a cancelled reading had already told does not bring it back', () async {
    await add(const BookAddingEvent.pick());

    repository.reading!.add(BookAddingReady(preparedBook()));
    bloc.add(const BookAddingEvent.cancel());
    await pumpEventQueue();

    expect(bloc.state.data, BookAddingData.empty);
  });

  test('a cancel added while the file is being chosen stops the reading it starts', () async {
    picker.gate = Completer<void>();
    bloc
      ..add(const BookAddingEvent.pick())
      ..add(const BookAddingEvent.cancel());
    await pumpEventQueue();

    picker.gate!.complete();
    await pumpEventQueue();

    expect(repository.ended, repository.readings);
    expect(bloc.state.data, BookAddingData.empty);
  });

  test('a second pick starts no second reading', () async {
    picker.gate = Completer<void>();
    bloc
      ..add(const BookAddingEvent.pick())
      ..add(const BookAddingEvent.pick());
    await pumpEventQueue();
    picker.gate!.complete();
    await pumpEventQueue();
    await add(const BookAddingEvent.pick());

    expect(picker.picks, 1);
    expect(repository.readings, 1);
  });

  for (final (how, fails) in const [('closed', false), ('failed', true)]) {
    test('a pick asked for while the picker is up is ignored, also when it $how', () async {
      picker
        ..file = null
        ..failure = fails ? const BookPickException('PlatformException') : null
        ..gate = Completer<void>();
      bloc
        ..add(const BookAddingEvent.pick())
        ..add(const BookAddingEvent.pick());
      await pumpEventQueue();
      picker.gate!.complete();
      await pumpEventQueue();

      expect(picker.picks, 1);

      // The picker is free again once it has answered.
      await add(const BookAddingEvent.pick());
      expect(picker.picks, 2);
    });

    test('two taps at once open the picker once, also when it $how at once', () async {
      picker
        ..file = null
        ..failure = fails ? const BookPickException('PlatformException') : null;

      bloc
        ..add(const BookAddingEvent.pick())
        ..add(const BookAddingEvent.pick());
      await pumpEventQueue();

      expect(picker.picks, 1);
    });
  }

  test('closing the bloc stops the reading and removes the copy', () async {
    await add(const BookAddingEvent.pick());

    await bloc.close();

    expect(repository.ended, 1);
    expect(picker.discarded, hasLength(1));
    expect(repository.saved, isEmpty);
  });

  test('a copy that starts after the bloc was closed is stopped', () async {
    picker.gate = Completer<void>();
    await add(const BookAddingEvent.pick());
    await bloc.close();
    expect(picker.cancels, 0);

    picker.onCopying!();

    expect(picker.cancels, 1);
    picker.gate!.complete();
  });

  test('a file chosen after the bloc was closed is not read', () async {
    picker.gate = Completer<void>();
    bloc.add(const BookAddingEvent.pick());
    await pumpEventQueue();

    final closed = bloc.close();
    picker.gate!.complete();
    await closed;
    await pumpEventQueue();

    expect(repository.readings, 0);
    expect(picker.discarded, hasLength(1));
  });

  group('while the picker copies the chosen file', () {
    setUp(() {
      picker
        ..copies = true
        ..gate = Completer<void>();
    });

    test('the state is processing, with no name yet', () async {
      await add(const BookAddingEvent.pick());

      expect(bloc.state, isA<BookAdding$ProcessingState>());
      expect(bloc.state.data, BookAddingData.empty);

      picker.gate!.complete();
      await pumpEventQueue();
      expect(bloc.state.data.fileName, 'Dune.epub');
    });

    test('cancel stops the copy, and what still comes of it is not read', () async {
      await add(const BookAddingEvent.pick());

      await add(const BookAddingEvent.cancel());

      expect(picker.cancels, 1);
      expect(bloc.state, isA<BookAdding$IdleState>());
      picker.gate!.complete();
      await pumpEventQueue();
      expect(repository.readings, 0);
      expect(picker.discarded, hasLength(1));
    });

    test('a new pick starts right after a cancel', () async {
      await add(const BookAddingEvent.pick());
      await add(const BookAddingEvent.cancel());

      await add(const BookAddingEvent.pick());

      expect(picker.picks, 2);
    });

    test('closing the bloc stops the copy', () async {
      await add(const BookAddingEvent.pick());

      await bloc.close();

      expect(picker.cancels, 1);
    });

    test('a copy that ends with nothing is told, for its page to leave', () async {
      picker.file = null;
      await add(const BookAddingEvent.pick());

      picker.gate!.complete();
      await pumpEventQueue();

      expect(bloc.state, isA<BookAdding$IdleState>());
      expect(bloc.state.data.abandoned, isTrue);
    });

    test('no space for the copy is told apart', () async {
      picker.failure = const BookPickException('no_space');
      await add(const BookAddingEvent.pick());

      picker.gate!.complete();
      await pumpEventQueue();

      expect(bloc.state.data.noSpace, isTrue);
    });
  });

  test('cancel leaves a picker that is only up alone', () async {
    picker.gate = Completer<void>();
    await add(const BookAddingEvent.pick());

    await add(const BookAddingEvent.cancel());

    expect(picker.cancels, 0);
    picker.gate!.complete();
  });

  test('a full disk while saving is told apart', () async {
    await add(const BookAddingEvent.pick());
    await tell(BookAddingReady(preparedBook()));
    repository.saveFailure = const DatabaseException(
      'SqliteException(13): database or disk is full',
    );

    await add(_save);

    expect(bloc.state.data.noSpace, isTrue);
  });

  Future<void> ready() async {
    await add(const BookAddingEvent.pick());
    await tell(BookAddingReady(preparedBook()));
  }

  test('save stores what the user settled on, once', () async {
    await ready();

    bloc
      ..add(_save)
      ..add(_save);
    await pumpEventQueue();

    expect(repository.saved, [(title: 'Dune', author: null, language: 'ru', voice: 4)]);
    expect(bloc.state.data.addedId, 7);
    expect(bloc.state.data.alreadyAdded, isFalse);
  });

  test('a failed save is an error, and keeps the book', () async {
    await ready();
    repository.saveFailure = const DatabaseException('SqliteException(13): full');

    await add(_save);

    expect(bloc.state.data.error, isA<DatabaseException>());
    expect(bloc.state.data.book, isNotNull);
    expect(bloc.state.data.addedId, isNull);
  });

  test('there is nothing to save before a book is read', () async {
    await add(_save);

    expect(repository.saved, isEmpty);
  });
}
