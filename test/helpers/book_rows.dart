import 'package:database/database.dart';
import 'package:drift/drift.dart';

/// Stores a book with a chapter and a sentence for each of [chapters], [notes] notes and
/// [savedPlaces] saved places; gives its id.
Future<int> insertBook(
  AppDatabase database, {
  String title = 'Emma',
  String? author = 'Jane Austen',
  List<String> chapters = const <String>['One', 'Two'],
  int current = 0,
  bool finished = false,
  int? voice,
  int notes = 0,
  int savedPlaces = 0,
}) async {
  final id = await database
      .into(database.books)
      .insert(
        BooksCompanion.insert(
          title: title,
          author: Value(author),
          language: 'en',
          format: 'txt',
          sourceHash: title,
          voice: Value(voice),
          colorIndex: 3,
          sentenceCount: chapters.length,
          currentSentence: Value(current),
          finished: Value(finished),
          addedAt: DateTime(2026),
        ),
      );
  for (final (position, chapter) in chapters.indexed) {
    await database
        .into(database.chapters)
        .insert(
          ChaptersCompanion.insert(
            bookId: id,
            position: position,
            title: chapter,
            titleSpoken: true,
            firstSentence: position,
            sentenceCount: 1,
          ),
        );
    await database
        .into(database.sentences)
        .insert(
          SentencesCompanion.insert(
            bookId: id,
            position: position,
            chapter: position,
            paragraph: position,
            content: chapter,
          ),
        );
  }
  for (var i = 0; i < notes; i++) {
    await database
        .into(database.notes)
        .insert(
          NotesCompanion.insert(
            bookId: id,
            sentence: 0,
            quote: 'quote',
            content: 'note $i',
            createdAt: DateTime(2026),
            updatedAt: DateTime(2026),
          ),
        );
  }
  for (var i = 0; i < savedPlaces; i++) {
    await database
        .into(database.savedPlaces)
        .insert(
          SavedPlacesCompanion.insert(
            bookId: id,
            sentence: i,
            quote: 'quote',
            createdAt: DateTime(2026),
          ),
        );
  }
  return id;
}
