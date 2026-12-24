import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:isolate';
import 'dart:math' as math;
import 'dart:ui';

import 'package:anyaudiobook/_core/isolate/isolate_stream.dart';
import 'package:anyaudiobook/book_adding/data/book_adding_repository.dart';
import 'package:anyaudiobook/book_adding/data/pdf_text_source.dart';
import 'package:anyaudiobook/book_adding/models/book_adding_progress.dart';
import 'package:anyaudiobook/book_adding/models/prepared_book.dart';
import 'package:book_reader/book_reader.dart';
import 'package:clock/clock.dart';
import 'package:database/database.dart';
import 'package:drift/drift.dart' hide isNotNull, isNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

const String twoChapters = '''
Chapter 1

It was a quiet day. Nothing moved.

The second paragraph. It had two sentences.

Chapter 2

The end came. It was quick.
''';

/// A book of one chapter with [sentences] sentences.
BookText longBook(int sentences) => BookText(
  title: 'Long',
  author: null,
  language: 'en',
  chapters: <ChapterText>[
    ChapterText(
      title: 'All',
      titleSpoken: false,
      paragraphs: <List<String>>[
        for (var i = 0; i < sentences; i += 4)
          <String>[for (var j = i; j < i + 4 && j < sentences; j++) 'Sentence number $j of it.'],
      ],
    ),
  ],
);

PreparedBook prepared(BookText text, {String hash = 'hash'}) =>
    PreparedBook(text: text, sourceHash: hash, format: BookFormat.txt);

/// Tells its isolate's port to the test, then never comes back.
BookText spinningRead(Uint8List bytes, BookFormat format, {required String fileName}) {
  IsolateNameServer.lookupPortByName('spinning_read')!.send(Isolate.current.controlPort);
  while (true) {}
}

/// Ends its isolate with nothing said.
BookText exitingRead(Uint8List bytes, BookFormat format, {required String fileName}) =>
    Isolate.exit();

/// A job whose isolate dies of an error nothing catches, which quotes the book.
Stream<int> uncaughtJob() async* {
  Timer.run(() => throw StateError('It was a quiet day.'));
  await Completer<void>().future;
}

/// As [spinningRead], for the pages of a PDF.
BookText spinningPdf(
  List<PdfPageLines> pages,
  List<PdfOutlineEntry> outline, {
  required String fileName,
}) {
  IsolateNameServer.lookupPortByName('spinning_read')!.send(Isolate.current.controlPort);
  while (true) {}
}

/// Changes the file while it is being read.
class ChangingPdfTextSource extends FakePdfTextSource {
  ChangingPdfTextSource(this.change);

  final void Function(File file) change;

  @override
  Future<PdfContent> read(
    String path, {
    void Function(int page, int pages)? onPage,
    bool Function()? isCancelled,
  }) {
    change(File(path));
    return super.read(path, onPage: onPage, isCancelled: isCancelled);
  }
}

/// The most rows of sentences handed over at once.
class BatchSizes extends QueryInterceptor {
  int largest = 0;

  @override
  Future<void> runBatched(QueryExecutor executor, BatchedStatements statements) {
    if (statements.statements.any((sql) => sql.contains('"sentences"'))) {
      largest = math.max(largest, statements.arguments.length);
    }
    return executor.runBatched(statements);
  }
}

/// A reader with a fault whose message quotes the book.
BookText faultyRead(Uint8List bytes, BookFormat format, {required String fileName}) =>
    throw StateError('Could not read "${utf8.decode(bytes)}"');

/// PDF text from memory.
class FakePdfTextSource implements IPdfTextSource {
  FakePdfTextSource({this.pages = 2, this.failure, this.hold});

  final int pages;
  final Error? failure;

  /// Reading waits for it after the first page.
  final Future<void>? hold;

  /// What `isCancelled` last answered.
  bool? cancelled;
  final Completer<void> ended = Completer<void>();

  @override
  Future<PdfContent> read(
    String path, {
    void Function(int page, int pages)? onPage,
    bool Function()? isCancelled,
  }) async {
    if (failure case final Error failure) throw failure;
    for (var page = 1; page <= pages; page++) {
      cancelled = isCancelled?.call();
      if (cancelled ?? false) {
        ended.complete();
        throw const PdfReadCancelled();
      }
      onPage?.call(page, pages);
      if (page == 1) await hold;
    }
    return PdfContent(
      pages: <PdfPageLines>[
        for (var page = 1; page <= pages; page++)
          PdfPageLines(
            width: 400,
            height: 600,
            lines: <PdfLine>[
              PdfLine(
                text: 'This is the only line of page number $page here.',
                left: 40,
                top: 100,
                width: 300,
                height: 12,
              ),
            ],
          ),
      ],
      outline: const <PdfOutlineEntry>[],
    );
  }
}

/// A full disk: nothing can be committed.
class NoCommit extends QueryInterceptor {
  @override
  Future<void> commitTransaction(TransactionExecutor inner) async => throw StateError('disk full');
}

void main() {
  late Directory directory;
  late AppDatabase database;
  late BookAddingRepositoryImpl repository;

  BookAddingRepositoryImpl repositoryWith({
    IPdfTextSource? pdf,
    BookParser parse = readBook,
    PdfParser parsePdf = pdfBook,
    AppDatabase? on,
  }) => BookAddingRepositoryImpl(
    database: on ?? database,
    pdfTextSource: pdf ?? FakePdfTextSource(),
    parse: parse,
    parsePdf: parsePdf,
  );

  setUp(() async {
    directory = await Directory.systemTemp.createTemp('book_adding');
    database = AppDatabase(NativeDatabase.memory());
    repository = repositoryWith();
  });

  tearDown(() async {
    await database.close();
    await directory.delete(recursive: true);
  });

  /// Puts [next] in the place of the database in memory.
  Future<void> open(AppDatabase Function() next) async {
    // Closed first: drift counts the open ones.
    await database.close();
    database = next();
    repository = repositoryWith();
  }

  Future<String> file(String name, String content) async {
    final file = File('${directory.path}/$name');
    await file.writeAsString(content);
    return file.path;
  }

  Future<List<Object?>> everything() async => <Object?>[
    ...await database.select(database.books).get(),
    ...await database.select(database.chapters).get(),
    ...await database.select(database.sentences).get(),
  ];

  Future<PreparedBook> prepare(String path, String name) async {
    final last = await repository.prepare(path, fileName: name).last;
    return (last as BookAddingReady).book;
  }

  Future<int> save(PreparedBook book, {BookAddingRepositoryImpl? by}) =>
      (by ?? repository).save(book, title: 'Title', author: null, language: 'en', voice: null);

  group('prepare', () {
    test('reads a text file and says it is reading, with no total to promise', () async {
      final path = await file('story.txt', twoChapters);

      final progress = await repository.prepare(path, fileName: 'story.txt').toList();

      expect(progress, <Matcher>[
        isA<BookAddingReading>()
            .having((p) => p.done, 'done', 0)
            .having((p) => p.total, 'total', isNull),
        isA<BookAddingReady>()
            .having((p) => p.book.format, 'format', BookFormat.txt)
            .having((p) => p.book.sourceHash, 'hash', hasLength(64))
            .having((p) => p.book.text.chapters, 'chapters', hasLength(2)),
      ]);
    });

    test('counts the pages of a PDF', () async {
      final path = await file('paper.pdf', '%PDF-1.7 not really');

      final progress = await repository.prepare(path, fileName: 'paper.pdf').toList();

      expect(progress.whereType<BookAddingReading>().map((p) => (p.done, p.total)), <(int, int?)>[
        (0, null),
        (1, 2),
        (2, 2),
      ]);
      expect((progress.last as BookAddingReady).book.format, BookFormat.pdf);
    });

    test('a file added before is not read again', () async {
      final path = await file('story.txt', twoChapters);
      final id = await save(await prepare(path, 'story.txt'));
      // A reader that fails: it must not be asked.
      repository = repositoryWith(parse: faultyRead);

      final progress = await repository.prepare(path, fileName: 'renamed.txt').toList();

      expect(progress.last, isA<BookAddingAlreadyAdded>().having((p) => p.bookId, 'id', id));
    });

    test('a file of an unknown kind is a problem of the book', () async {
      final path = await file('book.mobi', 'nothing known');

      await expectLater(
        repository.prepare(path, fileName: 'book.mobi'),
        emitsInOrder(<Object>[
          isA<BookAddingReading>(),
          emitsError(
            isA<BookProblemException>().having(
              (e) => e.problem,
              'problem',
              BookProblem.unknownKind,
            ),
          ),
          emitsDone,
        ]),
      );
    });

    for (final name in <String>['gone.txt', 'gone.pdf']) {
      test('a file that cannot be read any more is damaged, and unnamed: $name', () async {
        await expectLater(
          repository.prepare('${directory.path}/$name', fileName: name),
          emitsInOrder(<Object>[
            isA<BookAddingReading>(),
            emitsError(
              isA<BookProblemException>().having((e) => '$e', 'text', isNot(contains('gone'))),
            ),
            emitsDone,
          ]),
        );
      });
    }

    test('a fault of a reader carries nothing of the book', () async {
      repository = repositoryWith(parse: faultyRead);
      final path = await file('story.txt', twoChapters);

      await expectLater(
        repository.prepare(path, fileName: 'story.txt'),
        emitsThrough(
          emitsError(
            isA<BookReadingException>().having(
              (e) => '$e',
              'text',
              allOf(contains('StateError'), isNot(contains('quiet'))),
            ),
          ),
        ),
      );
    });

    test('a fault of the PDF reader carries nothing of the file', () async {
      repository = repositoryWith(pdf: FakePdfTextSource(failure: StateError('secret words')));
      final path = await file('paper.pdf', '%PDF-1.7 not really');

      await expectLater(
        repository.prepare(path, fileName: 'paper.pdf'),
        emitsThrough(
          emitsError(
            isA<BookReadingException>().having((e) => '$e', 'text', isNot(contains('secret'))),
          ),
        ),
      );
    });

    /// Cancels the reading of [name] once [reader] is at work, and waits for its isolate to end.
    Future<void> cancelEnds(BookAddingRepositoryImpl reader, String name, String content) async {
      final told = ReceivePort();
      addTearDown(told.close);
      IsolateNameServer.registerPortWithName(told.sendPort, 'spinning_read');
      addTearDown(() => IsolateNameServer.removePortNameMapping('spinning_read'));
      final path = await file(name, content);

      final subscription = reader.prepare(path, fileName: name).listen((_) {});
      final isolate = Isolate(await told.first as SendPort);
      final exit = ReceivePort();
      addTearDown(exit.close);
      isolate.addOnExitListener(exit.sendPort);
      await subscription.cancel();

      // Completes only when the isolate is gone; otherwise the test times out.
      await exit.first;
    }

    test('cancelling ends the isolate that reads the text', () async {
      await cancelEnds(repositoryWith(parse: spinningRead), 'story.txt', twoChapters);
    });

    test('cancelling ends the isolate that puts a PDF together', () async {
      await cancelEnds(repositoryWith(parsePdf: spinningPdf), 'paper.pdf', '%PDF-1.7 not really');
    });

    test('a reading that ends with nothing is a fault, not a wait', () async {
      repository = repositoryWith(parse: exitingRead);
      final path = await file('story.txt', twoChapters);

      await expectLater(
        repository.prepare(path, fileName: 'story.txt'),
        emitsInOrder(<Object>[
          isA<BookAddingReading>(),
          emitsError(
            isA<BookReadingException>().having((e) => e.errorType, 'type', 'isolate ended'),
          ),
          emitsDone,
        ]),
      );
    });

    // Not through a parser: it cannot wait for the error of a later turn before it returns.
    test('an error nothing caught in an isolate carries nothing of the book', () async {
      await expectLater(
        onlyResult(isolateStream(uncaughtJob), (_) {}),
        throwsA(isA<BookReadingException>().having((e) => e.errorType, 'type', 'RemoteError')),
      );
    });

    final changes = <String, void Function(File file)>{
      'grew': (file) => file.writeAsStringSync(' more', mode: FileMode.append),
      'was written again at the same size': (file) => file.setLastModifiedSync(DateTime.utc(2020)),
      'was removed': (file) => file.deleteSync(),
    };
    for (final MapEntry(key: what, value: change) in changes.entries) {
      test('a PDF that $what after it was hashed is not taken', () async {
        repository = repositoryWith(pdf: ChangingPdfTextSource(change));
        final path = await file('paper.pdf', '%PDF-1.7 not really');

        await expectLater(
          repository.prepare(path, fileName: 'paper.pdf'),
          emitsThrough(
            emitsError(
              isA<BookProblemException>().having((e) => e.problem, 'problem', BookProblem.damaged),
            ),
          ),
        );
      });
    }

    test('cancelling stops the pages of a PDF', () async {
      final hold = Completer<void>();
      final pdf = FakePdfTextSource(hold: hold.future);
      repository = repositoryWith(pdf: pdf);
      final path = await file('paper.pdf', '%PDF-1.7 not really');
      final firstPage = Completer<void>();

      final subscription = repository.prepare(path, fileName: 'paper.pdf').listen((progress) {
        if (progress case BookAddingReading(done: 1)) firstPage.complete();
      });
      await firstPage.future;
      await subscription.cancel();
      hold.complete();

      await pdf.ended.future;
      expect(pdf.cancelled, isTrue);
    });
  });

  group('save', () {
    test('numbers the sentences through the chapters', () async {
      final book = await prepare(await file('story.txt', twoChapters), 'story.txt');

      final id = await withClock(Clock.fixed(DateTime.utc(2026, 5)), () => save(book));

      final row = await database.select(database.books).getSingle();
      final chapters = await (database.select(
        database.chapters,
      )..orderBy([(c) => OrderingTerm.asc(c.position)])).get();
      final sentences = await (database.select(
        database.sentences,
      )..orderBy([(s) => OrderingTerm.asc(s.position)])).get();
      final expected = <String>[
        for (final chapter in book.text.chapters)
          for (final paragraph in chapter.paragraphs) ...paragraph,
      ];
      expect(sentences.map((s) => s.content), expected);
      expect(sentences.map((s) => s.position), List<int>.generate(expected.length, (i) => i));
      expect(sentences.map((s) => s.bookId).toSet(), <int>{id});
      expect(sentences.map((s) => s.chapter).toSet(), <int>{0, 1});
      expect(chapters.map((c) => c.position), <int>[0, 1]);
      expect(chapters.first.firstSentence, 0);
      expect(chapters.last.firstSentence, chapters.first.sentenceCount);
      expect(chapters.first.sentenceCount + chapters.last.sentenceCount, expected.length);
      // Paragraphs are counted through the book: each starts where the one before ended.
      expect(sentences.map((s) => s.paragraph).toSet(), <int>{
        for (var i = 0; i < book.text.chapters.expand((c) => c.paragraphs).length; i++) i,
      });
      expect(row.sentenceCount, expected.length);
      expect(row.sourceHash, book.sourceHash);
      expect(row.format, 'txt');
      expect(row.title, 'Title');
      expect(row.addedAt.toUtc(), DateTime.utc(2026, 5));
    });

    test('gives books added one after another different colours', () async {
      for (var i = 0; i < 3; i++) {
        await save(prepared(longBook(1), hash: '$i'));
      }

      final books = await database.select(database.books).get();

      expect(books.map((b) => b.colorIndex), <int>[0, 1, 2]);
    });

    test('a failure in the middle leaves nothing of the book', () async {
      // Refuses the 700th sentence: in the database, so the transaction is the real one.
      await database.customStatement(
        'CREATE TRIGGER fail BEFORE INSERT ON sentences WHEN NEW.position = 699 '
        "BEGIN SELECT RAISE(ABORT, 'refused'); END",
      );

      await expectLater(
        save(prepared(longBook(2500))),
        throwsA(
          isA<DatabaseException>().having(
            (e) => '$e',
            'text',
            allOf(contains('refused'), isNot(contains('Sentence number'))),
          ),
        ),
      );

      expect(await everything(), isEmpty);
    });

    test('a commit that fails leaves nothing of the book', () async {
      await open(() => AppDatabase(NativeDatabase.memory().interceptWith(NoCommit())));

      await expectLater(save(prepared(longBook(10))), throwsA(isA<DatabaseException>()));

      expect(await everything(), isEmpty);
    });

    test('the same book saved twice at once is one book', () async {
      final book = prepared(longBook(3000));

      final ids = await Future.wait(<Future<int>>[save(book), save(book)]);

      expect(ids.toSet(), hasLength(1));
      expect(await database.select(database.books).get(), hasLength(1));
      expect(await database.select(database.sentences).get(), hasLength(3000));
    });

    test('the rows of a long book are handed over a few hundred at a time', () async {
      final sizes = BatchSizes();
      await open(() => AppDatabase(NativeDatabase.memory().interceptWith(sizes)));

      await save(prepared(longBook(1000)));

      expect(sizes.largest, 250);
    });

    test('timers run while a book of 20,000 sentences is saved', () async {
      await open(
        () => AppDatabase(
          NativeDatabase.createBackgroundConnection(File('${directory.path}/books.sqlite')),
        ),
      );
      // Opening is not part of the measure.
      await database.select(database.books).get();
      var ticks = 0;
      final timer = Timer.periodic(const Duration(milliseconds: 1), (_) => ticks++);
      addTearDown(timer.cancel);
      final watch = Stopwatch()..start();

      await save(prepared(longBook(20000)));

      timer.cancel();
      printOnFailure('saved in ${watch.elapsedMilliseconds} ms with $ticks ticks');
      // A statement run on this isolate lets no timer in until the whole save is over.
      expect(ticks, greaterThan(5));
      expect(await database.select(database.sentences).get(), hasLength(20000));
    });
  });
}
