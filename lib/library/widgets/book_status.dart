import 'package:anyaudiobook/_core/localization/generated/generated_localization.dart';
import 'package:anyaudiobook/library/models/library_book.dart';

/// How far a book is, in words.
String bookStatus(GeneratedLocalization localization, LibraryBook book) => switch (book) {
  LibraryBook(finished: true) => localization.libraryFinished,
  LibraryBook(started: false) => localization.libraryNotStarted,
  _ => localization.libraryChapterOf(book.chapter, book.chapterCount),
};
