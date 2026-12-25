import 'package:meta/meta.dart';

/// A sentence of a book that the listener marked to come back to.
@immutable
final class SavedPlace {
  const SavedPlace({
    required this.sentence,
    required this.quote,
    required this.chapter,
    required this.createdAt,
  });

  /// Its place in the book.
  final int sentence;

  /// Its words.
  final String quote;

  /// The number of its chapter, counted from 1.
  final int chapter;

  final DateTime createdAt;

  @override
  bool operator ==(Object other) =>
      other is SavedPlace &&
      other.sentence == sentence &&
      other.quote == quote &&
      other.chapter == chapter &&
      other.createdAt == createdAt;

  @override
  int get hashCode => Object.hash(sentence, quote, chapter, createdAt);

  /// Without the words: they are the book's.
  @override
  String toString() => 'SavedPlace{sentence: $sentence}';
}
