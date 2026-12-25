import 'dart:async';

import 'package:anyaudiobook/note_deletion/data/note_deletion_repository.dart';
import 'package:anyaudiobook/note_editing/data/note_editing_repository.dart';
import 'package:anyaudiobook/note_editing/models/note_draft.dart';
import 'package:anyaudiobook/notes/data/notes_repository.dart';
import 'package:anyaudiobook/notes/models/book_note.dart';
import 'package:anyaudiobook/notes/models/note_passage.dart';

/// A note about the books of `listeningBook`: four sentences to a chapter.
BookNote bookNote(
  int sentence, {
  int? id,
  int bookId = 1,
  String bookTitle = 'Emma',
  String? quote,
  String? content,
}) => BookNote(
  id: id ?? bookId * 1000 + sentence,
  bookId: bookId,
  bookTitle: bookTitle,
  sentence: sentence,
  quote: quote ?? 'Sentence $sentence.',
  content: content ?? 'A thought about $sentence',
  chapter: sentence ~/ 4 + 1,
);

typedef SavedNote = ({int? id, int bookId, int sentence, String content});

/// Notes in memory, for everything that reads, writes and deletes them.
class FakeNotes implements INotesRepository, INoteEditingRepository, INoteDeletionRepository {
  FakeNotes([Iterable<BookNote> notes = const <BookNote>[]]) : notes = notes.toList();

  final Set<StreamController<void>> _watchers = <StreamController<void>>{};

  /// By book and in the order of each.
  final List<BookNote> notes;

  /// What was saved and deleted, in order, the failures too.
  final List<SavedNote> saved = <SavedNote>[];
  final List<int> deleted = <int>[];

  /// The words of a sentence without a note.
  String Function(int sentence) quoteOf = (sentence) => 'Sentence $sentence.';

  /// What stands around every sentence.
  NotePassage around = const NotePassage(
    chapterTitle: 'A Scandal in Bohemia',
    before: 'Before it.',
    after: 'After it.',
  );

  /// Each fails what it is named for while set.
  Exception? watchFailure;
  Exception? passageFailure;
  Exception? loadFailure;
  Exception? saveFailure;
  Exception? deleteFailure;

  /// Holds every save and deletion back until it is completed, while set.
  Completer<void>? gate;

  /// Holds the reading of a note back, while set.
  Completer<void>? loadGate;

  bool get isListenedTo => _watchers.isNotEmpty;

  @override
  Stream<List<BookNote>> watchAll() => _watch((_) => true);

  @override
  Stream<List<BookNote>> watchBook(int bookId) => _watch((note) => note.bookId == bookId);

  Stream<List<BookNote>> _watch(bool Function(BookNote note) test) {
    final controller = StreamController<void>();
    controller
      ..onListen = () {
        _watchers.add(controller);
        if (watchFailure case final Exception failure) {
          controller.addError(failure);
        } else {
          controller.add(null);
        }
      }
      // Async, so that the future of a cancel belongs to the zone of the test, which runs it.
      ..onCancel = () async {
        _watchers.remove(controller);
        unawaited(controller.close());
      };
    return controller.stream.map((_) => [...notes.where(test)]);
  }

  void _tell() {
    for (final watcher in _watchers) {
      watcher.add(null);
    }
  }

  @override
  Future<NotePassage> passage({required int bookId, required int sentence}) async =>
      passageFailure == null ? around : throw passageFailure!;

  @override
  Future<NoteDraft> load({int? id, required int bookId, required int sentence}) async {
    await loadGate?.future;
    if (loadFailure case final Exception failure) throw failure;
    final note = notes
        .where(
          (note) => id == null ? note.bookId == bookId && note.sentence == sentence : note.id == id,
        )
        .firstOrNull;
    if (note == null && id != null) throw StateError('There is no such note');
    return NoteDraft(
      id: note?.id,
      quote: note?.quote ?? quoteOf(sentence),
      content: note?.content ?? '',
    );
  }

  @override
  Future<void> save({
    int? id,
    required int bookId,
    required int sentence,
    required String content,
  }) async {
    saved.add((id: id, bookId: bookId, sentence: sentence, content: content));
    await gate?.future;
    if (saveFailure case final Exception failure) throw failure;
    final index = notes.indexWhere((note) => note.id == id);
    if (index == -1) {
      notes
        ..add(bookNote(sentence, bookId: bookId, quote: quoteOf(sentence), content: content))
        ..sort(
          (a, b) => a.bookId == b.bookId
              ? a.sentence.compareTo(b.sentence)
              : a.bookId.compareTo(b.bookId),
        );
    } else {
      final old = notes[index];
      notes[index] = bookNote(
        old.sentence,
        id: old.id,
        bookId: old.bookId,
        bookTitle: old.bookTitle,
        quote: old.quote,
        content: content,
      );
    }
    _tell();
  }

  @override
  Future<void> delete(int id) async {
    deleted.add(id);
    await gate?.future;
    if (deleteFailure case final Exception failure) throw failure;
    notes.removeWhere((note) => note.id == id);
    _tell();
  }
}
