import 'package:meta/meta.dart';

/// Where in its book the sentence of a note stands.
@immutable
final class NotePassage {
  const NotePassage({required this.chapterTitle, required this.before, required this.after});

  final String chapterTitle;

  /// The words just before the sentence in its paragraph; empty at its start.
  final String before;

  /// The words just after it; empty at the end of its paragraph.
  final String after;

  @override
  bool operator ==(Object other) =>
      other is NotePassage &&
      other.chapterTitle == chapterTitle &&
      other.before == before &&
      other.after == after;

  @override
  int get hashCode => Object.hash(chapterTitle, before, after);

  /// Without the words: they are the book's.
  @override
  String toString() => 'NotePassage{}';
}
