import 'dart:async';
import 'dart:io';
import 'dart:isolate';

import 'package:anyaudiobook/_core/isolate/isolate_stream.dart';
import 'package:anyaudiobook/book_adding/data/pdf_text_source.dart';
import 'package:anyaudiobook/book_adding/models/book_adding_progress.dart';
import 'package:anyaudiobook/book_adding/models/prepared_book.dart';
import 'package:book_reader/book_reader.dart';
import 'package:clock/clock.dart';
import 'package:collection/collection.dart';
import 'package:crypto/crypto.dart';
import 'package:database/database.dart';
import 'package:drift/drift.dart';
import 'package:meta/meta.dart';

/// Turns a chosen file into a book of the library.
abstract interface class IBookAddingRepository {
  /// Reads the file at [path], whose name is [fileName]: [BookAddingReading] while it works, then
  /// [BookAddingReady], or [BookAddingAlreadyAdded] for a file that is in the library. Cancelling
  /// the subscription stops the reading.
  ///
  /// The stream fails with a [BookProblemException] for a file that cannot be read, and with a
  /// [BookReadingException] for a fault of the reading itself.
  Stream<BookAddingProgress> prepare(String path, {required String fileName});

  /// Stores [book] and gives its id: all of it, or nothing. The id of the stored one when the same
  /// file is in the library already.
  Future<int> save(
    PreparedBook book, {
    required String title,
    required String? author,
    required String language,
    required int? voice,
  });
}

/// A fault while a book was read: a bug, not something wrong with the file.
///
/// The message of the error itself may quote the book or name the file, so only its type is kept.
final class BookReadingException implements Exception {
  const BookReadingException(this.errorType);

  final String errorType;

  @override
  String toString() => 'BookReadingException($errorType)';
}

/// Reads any book but a PDF, as [readBook] does. A top-level or static function: it runs on another
/// isolate.
typedef BookParser = BookText Function(
  Uint8List bytes,
  BookFormat format, {
  required String fileName,
});

/// Puts a PDF's pages together, as [pdfBook] does. A top-level or static function: it runs on
/// another isolate.
typedef PdfParser = BookText Function(
  List<PdfPageLines> pages,
  List<PdfOutlineEntry> outline, {
  required String fileName,
});

/// How many sentences are handed to the database at a time.
const int _sentenceBatch = 250;

/// [IBookAddingRepository] over the app's database. The work that takes long (hashing, telling the
/// kind, reading the text) runs on other isolates.
final class BookAddingRepositoryImpl implements IBookAddingRepository {
  const BookAddingRepositoryImpl({
    required this._database,
    required this._pdfTextSource,
    this._parse = readBook,
    this._parsePdf = pdfBook,
  });

  final AppDatabase _database;
  final IPdfTextSource _pdfTextSource;
  final BookParser _parse;
  final PdfParser _parsePdf;

  @override
  Stream<BookAddingProgress> prepare(String path, {required String fileName}) {
    final controller = StreamController<BookAddingProgress>();
    var cancelled = false;
    StreamSubscription<Object?>? running;

    /// The one result of [job] on a new isolate. A cancelled job never completes.
    Future<T> inIsolate<T>(Stream<T> Function() job) =>
        onlyResult(isolateStream(job), (subscription) => running = subscription);

    Future<void> read() async {
      controller.add(const BookAddingReading(done: 0, total: null));
      final source = await inIsolate(_sourceJob(path, _extension(fileName)));
      final id = await _idOf(source.hash);
      if (cancelled) return;
      if (id != null) return controller.add(BookAddingAlreadyAdded(id));

      final BookText text;
      if (source.bytes case final TransferableTypedData bytes) {
        text = await inIsolate(_textJob(_parse, bytes, source.format, fileName));
      } else {
        final content = await _readPdf(
          path,
          onPage: (page, pages) {
            if (!cancelled) controller.add(BookAddingReading(done: page, total: pages));
          },
          isCancelled: () => cancelled,
        );
        if (cancelled) return;
        // The pages are read from the path again: they must be of the file that was hashed.
        if (_stamp(path) != source.stamp) throw const BookProblemException(BookProblem.damaged);
        text = await inIsolate(_pdfJob(_parsePdf, content, fileName));
      }
      controller.add(
        BookAddingReady(PreparedBook(text: text, sourceHash: source.hash, format: source.format)),
      );
    }

    controller
      ..onListen = () async {
        try {
          await read();
        } on Object catch (error, stackTrace) {
          // After a cancel an error comes from what was stopped: nobody is waiting for it.
          if (!cancelled) controller.addError(error, stackTrace);
        }
        unawaited(controller.close());
      }
      ..onCancel = () {
        cancelled = true;
        unawaited(running?.cancel());
      };
    return controller.stream;
  }

  @override
  Future<int> save(
    PreparedBook book, {
    required String title,
    required String? author,
    required String language,
    required int? voice,
  }) => _database.transaction(() async {
    // Asked inside the transaction: of two saves of one file, the second finds the first's book.
    if (await _idOf(book.sourceHash) case final int id) return id;

    final chapters = book.text.chapters;
    final sentenceCounts = <int>[
      for (final chapter in chapters)
        chapter.paragraphs.fold(0, (sum, paragraph) => sum + paragraph.length),
    ];
    final id = await _database
        .into(_database.books)
        .insert(
          BooksCompanion.insert(
            title: title,
            author: Value(author),
            language: language,
            format: book.format.name,
            sourceHash: book.sourceHash,
            voice: Value(voice),
            colorIndex: await _nextColor(),
            sentenceCount: sentenceCounts.sum,
            addedAt: clock.now(),
          ),
        );

    var first = 0;
    final rows = <ChaptersCompanion>[];
    for (final (position, chapter) in chapters.indexed) {
      rows.add(
        ChaptersCompanion.insert(
          bookId: id,
          position: position,
          title: chapter.title,
          titleSpoken: chapter.titleSpoken,
          firstSentence: first,
          sentenceCount: sentenceCounts[position],
        ),
      );
      first += sentenceCounts[position];
    }
    await _database.batch((batch) => batch.insertAll(_database.chapters, rows));
    // In portions: the rows of a long book are many, and the UI gets its turn between them.
    for (final rows in _sentences(id, chapters).slices(_sentenceBatch)) {
      await _database.batch((batch) => batch.insertAll(_database.sentences, rows));
    }
    return id;
  });

  Future<int?> _idOf(String sourceHash) async {
    final query = _database.select(_database.books)
      ..where((book) => book.sourceHash.equals(sourceHash));
    return (await query.getSingleOrNull())?.id;
  }

  /// The colour after that of the newest book, so that neighbours in the library differ.
  Future<int> _nextColor() async {
    final highest = _database.books.colorIndex.max();
    final query = _database.selectOnly(_database.books)..addColumns(<Expression<int>>[highest]);
    return switch ((await query.getSingle()).read(highest)) {
      final int color => color + 1,
      null => 0,
    };
  }

  Future<PdfContent> _readPdf(
    String path, {
    required void Function(int page, int pages) onPage,
    required bool Function() isCancelled,
  }) async {
    try {
      return await _pdfTextSource.read(path, onPage: onPage, isCancelled: isCancelled);
    } on Object catch (error, stackTrace) {
      Error.throwWithStackTrace(_withoutContent(error), stackTrace);
    }
  }
}

/// The one value of [job], the stream of an isolate; [listening] is given the subscription, to
/// cancel it with. Fails when the isolate ends with nothing, and never completes once cancelled.
@visibleForTesting
Future<T> onlyResult<T>(
  Stream<T> job,
  void Function(StreamSubscription<T> subscription) listening,
) {
  final result = Completer<T>();
  listening(
    job.listen(
      (value) {
        if (!result.isCompleted) result.complete(value);
      },
      onError: (Object error, StackTrace stackTrace) {
        if (result.isCompleted) return;
        result.completeError(
          // The text of a RemoteError is that of an error nothing caught: it may quote the book.
          error is RemoteError ? const BookReadingException('RemoteError') : error,
          stackTrace,
        );
      },
      onDone: () {
        if (result.isCompleted) return;
        result.completeError(const BookReadingException('isolate ended'), StackTrace.current);
      },
      cancelOnError: true,
    ),
  );
  return result.future;
}

/// The rows of the text, numbered through the whole book.
Iterable<SentencesCompanion> _sentences(int bookId, List<ChapterText> chapters) sync* {
  var position = 0;
  var paragraph = 0;
  for (final (chapter, ChapterText(:paragraphs)) in chapters.indexed) {
    for (final sentences in paragraphs) {
      for (final sentence in sentences) {
        yield SentencesCompanion.insert(
          bookId: bookId,
          position: position++,
          chapter: chapter,
          paragraph: paragraph,
          content: sentence,
        );
      }
      paragraph++;
    }
  }
}

String _extension(String fileName) => switch (fileName.lastIndexOf('.')) {
  -1 => '',
  final int dot => fileName.substring(dot),
};

/// What the first look at a file tells. The bytes of a PDF are not kept: it is read from its path.
typedef _Source = ({String hash, BookFormat format, TransferableTypedData? bytes, _Stamp stamp});

/// What tells that a file has been changed; a file that is gone has a size of -1.
typedef _Stamp = ({int size, DateTime modified});

_Stamp _stamp(String path) {
  final stat = FileStat.statSync(path);
  return (size: stat.size, modified: stat.modified);
}

// The jobs are made by top-level functions, so that their closures capture their arguments and
// nothing else.

Stream<_Source> Function() _sourceJob(String path, String extension) => () async* {
  try {
    // Taken before the bytes: a change from here on shows.
    final stamp = _stamp(path);
    final bytes = await File(path).readAsBytes();
    final format = bookFormat(bytes, extension);
    yield (
      hash: sha256.convert(bytes).toString(),
      format: format,
      bytes: format == BookFormat.pdf ? null : TransferableTypedData.fromList(<Uint8List>[bytes]),
      stamp: stamp,
    );
  } on Object catch (error, stackTrace) {
    Error.throwWithStackTrace(_withoutContent(error), stackTrace);
  }
};

Stream<BookText> Function() _textJob(
  BookParser parse,
  TransferableTypedData bytes,
  BookFormat format,
  String fileName,
) => () async* {
  try {
    yield parse(bytes.materialize().asUint8List(), format, fileName: fileName);
  } on Object catch (error, stackTrace) {
    Error.throwWithStackTrace(_withoutContent(error), stackTrace);
  }
};

Stream<BookText> Function() _pdfJob(PdfParser parse, PdfContent content, String fileName) =>
    () async* {
      try {
        yield parse(content.pages, content.outline, fileName: fileName);
      } on Object catch (error, stackTrace) {
        Error.throwWithStackTrace(_withoutContent(error), stackTrace);
      }
    };

/// [error] as it may leave the reading: nothing in it from the file or about its path.
Exception _withoutContent(Object error) => switch (error) {
  BookProblemException() => error,
  PdfReadCancelled() => error,
  // Gone, or no longer allowed to be read: the user can only choose another file.
  FileSystemException() => const BookProblemException(BookProblem.damaged),
  _ => BookReadingException('${error.runtimeType}'),
};
