import 'dart:async';

import 'package:anyaudiobook/book_adding/data/book_adding_repository.dart';
import 'package:anyaudiobook/book_adding/data/book_file_picker.dart';
import 'package:anyaudiobook/book_adding/models/book_adding_progress.dart';
import 'package:anyaudiobook/book_adding/models/picked_book.dart';
import 'package:anyaudiobook/book_adding/models/prepared_book.dart';
import 'package:book_reader/book_reader.dart';

/// What a save was asked to store.
typedef SavedBook = ({String title, String? author, String language, int? voice});

/// A repository a test drives by hand: what is added to [reading] is what the reading tells.
class FakeBookAddingRepository implements IBookAddingRepository {
  /// The reading in progress, or the last one.
  StreamController<BookAddingProgress>? reading;

  /// How many readings were started.
  int readings = 0;

  /// How many of them were stopped or have ended.
  int ended = 0;

  final List<SavedBook> saved = <SavedBook>[];

  /// Fails every save while set.
  Exception? saveFailure;

  /// Holds every save until completed.
  Completer<void>? saveGate;

  @override
  Stream<BookAddingProgress> prepare(String path, {required String fileName}) {
    readings++;
    // A test may leave it open: nothing waits for it.
    // ignore: close_sinks
    final controller = StreamController<BookAddingProgress>()
      ..onCancel = () async {
        // Async, so that the future of a cancel belongs to the zone of the test, which runs it.
        ended++;
      };
    reading = controller;
    return controller.stream;
  }

  @override
  Future<int> save(
    PreparedBook book, {
    required String title,
    required String? author,
    required String language,
    required int? voice,
  }) async {
    await saveGate?.future;
    if (saveFailure case final Exception error) throw error;
    saved.add((title: title, author: author, language: language, voice: voice));
    return 7;
  }
}

/// A picker that gives [file] at once, or waits for [gate].
class FakeBookFilePicker implements IBookFilePicker {
  FakeBookFilePicker([this.file = const PickedBook(path: '/tmp/Dune.epub', name: 'Dune.epub')]);

  /// `null` for a closed picker.
  PickedBook? file;

  Exception? failure;

  Completer<void>? gate;

  int picks = 0;

  /// Tells that a copy has started, as Android's picker does, before it waits for [gate].
  bool copies = false;

  int cancels = 0;

  /// What the last pick gave to be told of a copy by, to tell it late.
  void Function()? onCopying;

  final List<PickedBook> discarded = <PickedBook>[];

  @override
  Future<PickedBook?> pick({void Function()? onCopying}) async {
    picks++;
    this.onCopying = onCopying;
    if (copies) onCopying?.call();
    await gate?.future;
    if (failure case final Exception error) throw error;
    return file;
  }

  @override
  Future<void> cancel() async => cancels++;

  @override
  Future<void> discard(PickedBook book) async => discarded.add(book);
}

PreparedBook preparedBook({
  String title = 'The Adventures of Sherlock Holmes',
  String? author = 'Arthur Conan Doyle',
  String language = 'en',
  List<String> chapters = const <String>['A Scandal in Bohemia', 'The Red-Headed League'],
}) => PreparedBook(
  text: BookText(
    title: title,
    author: author,
    language: language,
    chapters: <ChapterText>[
      for (final chapter in chapters)
        ChapterText(
          title: chapter,
          titleSpoken: true,
          paragraphs: <List<String>>[
            <String>[chapter],
          ],
        ),
    ],
  ),
  sourceHash: 'hash',
  format: BookFormat.epub,
);
