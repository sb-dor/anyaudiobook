import 'package:anyaudiobook/library/models/library_book.dart';
import 'package:drift/drift.dart';

/// A row of the library's query as a [LibraryBook].
LibraryBook libraryBookFromRow(QueryRow row) {
  final current = row.read<int>('current_sentence');
  final count = row.read<int>('sentence_count');
  final finished = row.read<bool>('finished');
  final chapterSize = row.readNullable<int>('chapter_sentences') ?? 0;
  return LibraryBook(
    id: row.read<int>('id'),
    title: row.read<String>('title'),
    author: row.readNullable<String>('author'),
    colorIndex: row.read<int>('color_index'),
    chapter: (row.readNullable<int>('chapter') ?? 0) + 1,
    chapterCount: row.read<int>('chapter_count'),
    currentQuote: row.readNullable<String>('quote'),
    chapterProgress: chapterSize == 0
        ? 0
        : (current - row.read<int>('first_sentence')) / chapterSize,
    progress: finished
        ? 1
        : count == 0
        ? 0
        : current / count,
    finished: finished,
    openedAt: row.readNullable<DateTime>('opened_at'),
  );
}
