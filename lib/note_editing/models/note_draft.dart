import 'package:meta/meta.dart';

/// The longest note, in characters as the listener counts them.
const int noteMaxLength = 5000;

/// What there is to write about a sentence.
@immutable
final class NoteDraft {
  const NoteDraft({required this.id, required this.quote, required this.content});

  /// `null` for a note that is not saved yet.
  final int? id;

  /// The words of the sentence.
  final String quote;

  /// What is saved; empty for a new note.
  final String content;

  @override
  bool operator ==(Object other) =>
      other is NoteDraft && other.id == id && other.quote == quote && other.content == content;

  @override
  int get hashCode => Object.hash(id, quote, content);

  /// Without the words: they are the book's and the listener's.
  @override
  String toString() => 'NoteDraft{id: $id}';
}
