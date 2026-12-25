import 'package:meta/meta.dart';

/// What the listener wrote about a sentence of a book.
@immutable
final class BookNote {
  const BookNote({
    required this.id,
    required this.bookId,
    required this.bookTitle,
    required this.sentence,
    required this.quote,
    required this.content,
    required this.chapter,
  });

  final int id;
  final int bookId;
  final String bookTitle;

  /// The place of the sentence in the book.
  final int sentence;

  /// The words of the sentence.
  final String quote;

  /// The listener's text.
  final String content;

  /// The number of its chapter, counted from 1.
  final int chapter;

  @override
  bool operator ==(Object other) =>
      other is BookNote &&
      other.id == id &&
      other.bookId == bookId &&
      other.bookTitle == bookTitle &&
      other.sentence == sentence &&
      other.quote == quote &&
      other.content == content &&
      other.chapter == chapter;

  @override
  int get hashCode => Object.hash(id, bookId, bookTitle, sentence, quote, content, chapter);

  /// Without the words: they are the book's and the listener's.
  @override
  String toString() => 'BookNote{id: $id}';
}
