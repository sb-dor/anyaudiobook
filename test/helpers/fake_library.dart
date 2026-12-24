import 'dart:async';

import 'package:anyaudiobook/library/data/library_repository.dart';
import 'package:anyaudiobook/library/models/library_book.dart';

/// A library held in memory: [emit] changes what every watcher sees.
class FakeLibraryRepository implements ILibraryRepository {
  FakeLibraryRepository([this.books = const <LibraryBook>[]]);

  List<LibraryBook> books;

  /// Fails every watch while set.
  Exception? failure;

  /// How many streams are being listened to.
  int get listeners => _watchers.length;

  final Set<StreamController<List<LibraryBook>>> _watchers =
      <StreamController<List<LibraryBook>>>{};

  void emit(List<LibraryBook> next) {
    books = next;
    for (final watcher in _watchers) {
      watcher.add(next);
    }
  }

  @override
  Stream<List<LibraryBook>> watchBooks() {
    final controller = StreamController<List<LibraryBook>>();
    controller
      ..onListen = () {
        _watchers.add(controller);
        if (failure case final Exception error) {
          controller.addError(error);
        } else {
          controller.add(books);
        }
      }
      // Async, so that the future of a cancel belongs to the zone of the test, which runs it.
      ..onCancel = () async {
        _watchers.remove(controller);
        unawaited(controller.close());
      };
    return controller.stream;
  }
}

/// A book of the library, of which a test names what it looks at.
LibraryBook libraryBook(
  int id, {
  String title = 'Treasure Island',
  String? author = 'R. L. Stevenson',
  int colorIndex = 1,
  int chapter = 21,
  int chapterCount = 34,
  String? currentQuote = 'All emotions, and that one particularly.',
  double progress = .6,
  bool finished = false,
  DateTime? openedAt,
}) => LibraryBook(
  id: id,
  title: title,
  author: author,
  colorIndex: colorIndex,
  chapter: chapter,
  chapterCount: chapterCount,
  currentQuote: currentQuote,
  chapterProgress: 0,
  progress: progress,
  finished: finished,
  openedAt: openedAt,
);
