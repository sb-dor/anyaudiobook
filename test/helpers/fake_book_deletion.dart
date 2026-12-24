import 'dart:async';

import 'package:anyaudiobook/book_deletion/data/book_deletion_repository.dart';

import 'fake_library.dart';

/// Deletion in memory; a deleted book leaves [library] when one is given.
class FakeBookDeletionRepository implements IBookDeletionRepository {
  FakeBookDeletionRepository({this.library, this.notes = 0, this.savedPlaces = 0});

  final FakeLibraryRepository? library;

  int notes;
  int savedPlaces;

  Exception? lossesFailure;
  Exception? deleteFailure;

  /// Holds every deletion until completed.
  Completer<void>? deleteGate;

  final List<int> deleted = <int>[];

  @override
  Future<BookLosses> losses(int id) async {
    if (lossesFailure case final Exception error) throw error;
    return (notes: notes, savedPlaces: savedPlaces);
  }

  @override
  Future<void> delete(int id) async {
    await deleteGate?.future;
    if (deleteFailure case final Exception error) throw error;
    deleted.add(id);
    if (library case final library?) {
      library.emit([
        for (final book in library.books)
          if (book.id != id) book,
      ]);
    }
  }
}
