import 'package:meta/meta.dart';

/// What the user may change about a book.
@immutable
final class BookDraft {
  const BookDraft({
    required this.title,
    required this.author,
    required this.language,
    required this.voice,
  });

  final String title;

  final String? author;

  /// One of the speech languages, or `na` for the voice to work it out itself.
  final String language;

  /// The voice of this book; `null` for the default one.
  final int? voice;

  BookDraft copyWith({
    String? title,
    String? Function()? author,
    String? language,
    int? Function()? voice,
  }) => BookDraft(
    title: title ?? this.title,
    author: author == null ? this.author : author(),
    language: language ?? this.language,
    voice: voice == null ? this.voice : voice(),
  );

  @override
  bool operator ==(Object other) =>
      other is BookDraft &&
      other.title == title &&
      other.author == author &&
      other.language == language &&
      other.voice == voice;

  @override
  int get hashCode => Object.hash(title, author, language, voice);

  @override
  String toString() => 'BookDraft{language: $language, voice: $voice}';
}
