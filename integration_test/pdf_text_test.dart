import 'dart:io';
import 'dart:typed_data';

import 'package:anyaudiobook/book_adding/data/pdf_text_source.dart';
import 'package:book_reader/book_reader.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';

import 'pdf_files.dart';

/// A page of [texts], one under the other.
List<PdfTestLine> page(List<String> texts) => [
  for (final (index, text) in texts.indexed) (x: 50, y: 500 - index * 14, text: text),
];

List<String> textsOf(PdfPageLines page) => [for (final line in page.lines) line.text];

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  const source = PdfTextSource();
  late Directory folder;

  setUp(() => folder = Directory.systemTemp.createTempSync('pdf_text_test'));
  tearDown(() => folder.deleteSync(recursive: true));

  String file(Uint8List bytes) =>
      (File('${folder.path}/book.pdf')..writeAsBytesSync(bytes)).path;

  Matcher throwsProblem(BookProblem problem) =>
      throwsA(isA<BookProblemException>().having((error) => error.problem, 'problem', problem));

  testWidgets('gives the lines of each page in reading order, where they stand', (_) async {
    final content = await source.read(
      file(
        pdfBytes([
          page(['The first line of the book', 'and its second line.']),
          page(['A line on the second page.']),
        ]),
      ),
    );

    expect(content.pages, hasLength(2));
    final first = content.pages.first;
    expect((first.width, first.height), (400, 600));
    expect(textsOf(first), ['The first line of the book', 'and its second line.']);
    expect(textsOf(content.pages.last), ['A line on the second page.']);
    final [top, bottom] = first.lines;
    expect(top.left, closeTo(50, 2));
    // The baseline is 500 points from the bottom, 100 from the top.
    expect(top.top, inInclusiveRange(86, 96));
    expect(top.height, inInclusiveRange(7, 16));
    expect(top.width, inInclusiveRange(100, 200));
    expect(bottom.top - top.top, closeTo(14, 3));
    expect(content.outline, isEmpty);
  });

  testWidgets('parts a word cut at a line end, and pieces far apart', (_) async {
    final content = await source.read(
      file(
        pdfBytes([
          [
            (x: 50, y: 500, text: 'He was re-'),
            (x: 50, y: 486, text: 'markable, and well-'),
            (x: 50, y: 472, text: 'Known to all.'),
            (x: 50, y: 400, text: 'On the left'),
            (x: 250, y: 400, text: 'On the right'),
          ],
        ]),
      ),
    );

    expect(textsOf(content.pages.single), [
      'He was re-',
      'markable, and well-',
      'Known to all.',
      'On the left',
      'On the right',
    ]);
  });

  testWidgets('places the lines of a rotated page as it is shown', (_) async {
    final content = await source.read(
      file(pdfBytes([page(['Upright on a turned page', 'and under it.'])], rotate: 90)),
    );

    final shown = content.pages.single;
    expect((shown.width, shown.height), (600, 400));
    expect(textsOf(shown), ['Upright on a turned page', 'and under it.']);
    final [top, bottom] = shown.lines;
    expect(top.left, closeTo(50, 2));
    expect(top.width, greaterThan(top.height));
    expect(bottom.top, greaterThan(top.top));
  });

  testWidgets('gives the outline with the lines under each', (_) async {
    final content = await source.read(
      file(
        pdfBytes(
          [
            page(['One']),
            page(['Two']),
          ],
          outline: [
            const PdfTestEntry('First', 0, [PdfTestEntry('Under it', 1)]),
            const PdfTestEntry('Second', 1),
          ],
        ),
      ),
    );

    expect([for (final entry in content.outline) (entry.title, entry.page)], [
      ('First', 0),
      ('Second', 1),
    ]);
    final under = content.outline.first.entries.single;
    expect((under.title, under.page), ('Under it', 1));
  });

  testWidgets('counts the pages as they are read', (_) async {
    final counted = <(int, int)>[];
    await source.read(
      file(
        pdfBytes([
          page(['One']),
          page(['Two']),
        ]),
      ),
      onPage: (page, pages) => counted.add((page, pages)),
    );

    expect(counted, [(1, 2), (2, 2)]);
  });

  testWidgets('stops between pages when cancelled', (_) async {
    final counted = <int>[];
    final read = source.read(
      file(
        pdfBytes([
          page(['One']),
          page(['Two']),
        ]),
      ),
      onPage: (page, _) => counted.add(page),
      isCancelled: () => counted.isNotEmpty,
    );

    await expectLater(read, throwsA(isA<PdfReadCancelled>()));
    expect(counted, [1]);
  });

  testWidgets('says locked for a document under a password', (_) async {
    final path = file(
      pdfBytes([
        page(['Secret']),
      ], locked: true),
    );

    await expectLater(source.read(path), throwsProblem(BookProblem.locked));
  });

  testWidgets('says damaged for a file that is no PDF inside', (_) async {
    final path = file(Uint8List.fromList('%PDF-1.7\nnothing else'.codeUnits));

    await expectLater(source.read(path), throwsProblem(BookProblem.damaged));
  });

  testWidgets('gives what pdfBook makes a book of', (_) async {
    final content = await source.read(
      file(
        pdfBytes(
          [
            page(['Chapter One', 'It was a long day and he was re-', 'markably tired.']),
          ],
          outline: [const PdfTestEntry('Chapter One', 0)],
        ),
      ),
    );

    final book = pdfBook(content.pages, content.outline, fileName: 'book.pdf');

    expect(book.chapters.single.title, 'Chapter One');
    expect(book.chapters.single.paragraphs, [
      ['Chapter One'],
      ['It was a long day and he was remarkably tired.'],
    ]);
  });
}
