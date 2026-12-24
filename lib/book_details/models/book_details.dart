import 'package:meta/meta.dart';

/// A book of the library as its details show it.
@immutable
final class BookDetails {
  const BookDetails({
    required this.id,
    required this.title,
    required this.author,
    required this.language,
    required this.voice,
    required this.colorIndex,
    required this.progress,
    required this.chapters,
  });

  final int id;

  final String title;

  final String? author;

  /// One of the speech languages, or `na` for the voice to work it out itself.
  final String language;

  /// The voice of this book; `null` for the default one.
  final int? voice;

  /// Which cover colour it has; any number, the colours go round.
  final int colorIndex;

  /// How much of the book is read, from 0 to 1.
  final double progress;

  /// The titles of the chapters, in order.
  final List<String> chapters;

  /// The book after its details were changed.
  BookDetails withChanges({
    required String title,
    required String? author,
    required String language,
    required int? voice,
  }) => BookDetails(
    id: id,
    title: title,
    author: author,
    language: language,
    voice: voice,
    colorIndex: colorIndex,
    progress: progress,
    chapters: chapters,
  );

  @override
  String toString() => 'BookDetails{id: $id}';
}
