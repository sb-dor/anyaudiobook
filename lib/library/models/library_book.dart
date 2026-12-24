import 'package:meta/meta.dart';

/// A book as the library shows it.
@immutable
final class LibraryBook {
  const LibraryBook({
    required this.id,
    required this.title,
    required this.author,
    required this.colorIndex,
    required this.chapter,
    required this.chapterCount,
    required this.currentQuote,
    required this.chapterProgress,
    required this.progress,
    required this.finished,
    required this.openedAt,
  });

  final int id;

  final String title;

  final String? author;

  /// Which cover colour it has; any number, the colours go round.
  final int colorIndex;

  /// The number of the chapter of the current sentence, counted from 1.
  final int chapter;

  final int chapterCount;

  /// The current sentence; `null` for a book without one.
  final String? currentQuote;

  /// How much of the current chapter is read, from 0 to 1.
  final double chapterProgress;

  /// How much of the book is read, from 0 to 1.
  final double progress;

  final bool finished;

  /// `null` until the book is opened.
  final DateTime? openedAt;

  bool get started => finished || progress > 0;

  @override
  bool operator ==(Object other) =>
      other is LibraryBook &&
      other.id == id &&
      other.title == title &&
      other.author == author &&
      other.colorIndex == colorIndex &&
      other.chapter == chapter &&
      other.chapterCount == chapterCount &&
      other.currentQuote == currentQuote &&
      other.chapterProgress == chapterProgress &&
      other.progress == progress &&
      other.finished == finished &&
      other.openedAt == openedAt;

  @override
  int get hashCode => Object.hash(
    id,
    title,
    author,
    colorIndex,
    chapter,
    chapterCount,
    currentQuote,
    chapterProgress,
    progress,
    finished,
    openedAt,
  );

  @override
  String toString() => 'LibraryBook{id: $id}';
}
