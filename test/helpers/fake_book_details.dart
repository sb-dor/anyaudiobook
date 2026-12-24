import 'dart:async';

import 'package:anyaudiobook/book_details/data/book_details_repository.dart';
import 'package:anyaudiobook/book_details/models/book_details.dart';

/// What a save of the details was asked to store.
typedef ChangedBook = ({int id, String title, String? author, String language, int? voice});

/// The books by id, in memory.
class FakeBookDetailsRepository implements IBookDetailsRepository {
  FakeBookDetailsRepository([BookDetails? book]) : book = book ?? bookDetails();

  /// `null` for a book that is gone.
  BookDetails? book;

  Exception? loadFailure;
  Exception? saveFailure;

  /// Holds every save until completed.
  Completer<void>? saveGate;

  final List<ChangedBook> saved = <ChangedBook>[];

  @override
  Future<BookDetails> load(int id) async {
    if (loadFailure case final Exception error) throw error;
    return book ?? (throw const BookNotFoundException());
  }

  @override
  Future<void> save(
    int id, {
    required String title,
    required String? author,
    required String language,
    required int? voice,
  }) async {
    await saveGate?.future;
    if (saveFailure case final Exception error) throw error;
    if (book == null) throw const BookNotFoundException();
    saved.add((id: id, title: title, author: author, language: language, voice: voice));
  }
}

BookDetails bookDetails({
  int id = 2,
  String title = 'Treasure Island',
  String? author = 'R. L. Stevenson',
  String language = 'en',
  int? voice,
  List<String> chapters = const <String>['The Old Sea-dog', 'Black Dog'],
}) => BookDetails(
  id: id,
  title: title,
  author: author,
  language: language,
  voice: voice,
  colorIndex: 1,
  progress: .5,
  chapters: chapters,
);
