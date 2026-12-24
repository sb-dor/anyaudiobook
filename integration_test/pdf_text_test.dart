import 'dart:io';
import 'dart:typed_data';

import 'package:anyaudiobook/book_adding/data/pdf_text_source.dart';
import 'package:book_reader/book_reader.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';

import 'pdf_files.dart';

/// A page of [texts], one under the other.
List<PdfTestLine> page(List<String> texts) => [
  for (final (index, text) in texts.indexed) PdfTestLine(50, 500 - index * 14, text),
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
            const PdfTestLine(50, 500, 'He was re-'),
            const PdfTestLine(50, 486, 'markable, and well-'),
            const PdfTestLine(50, 472, 'Known to all.'),
            const PdfTestLine(50, 400, 'On the left'),
            const PdfTestLine(250, 400, 'On the right'),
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

  for (final (angle, width, height) in [(90, 600, 400), (180, 400, 600), (270, 600, 400)]) {
    testWidgets('places the lines of a page turned $angle degrees as it is shown', (_) async {
      // Near the top of the page as shown.
      final y = height - 100.0;
      final content = await source.read(
        file(
          pdfBytes([
            [
              PdfTestLine(50, y, 'Upright on a turned page'),
              PdfTestLine(50, y - 14, 'and under it.'),
            ],
          ], rotate: angle),
        ),
      );

      final shown = content.pages.single;
      expect((shown.width, shown.height), (width, height));
      expect(textsOf(shown), ['Upright on a turned page', 'and under it.']);
      final [top, bottom] = shown.lines;
      expect(top.left, closeTo(50, 2));
      expect(top.top, inInclusiveRange(86, 96));
      expect(top.width, greaterThan(top.height));
      expect(bottom.top, greaterThan(top.top));
    });
  }

  testWidgets('keeps a dash that starts a line with the words after it', (_) async {
    final content = await source.read(
      file(pdfBytes([page([r'\227 No, said the man.'])])),
    );

    expect(textsOf(content.pages.single), ['\u2014 No, said the man.']);
  });

  testWidgets('reads a page typeset like a novel, with a drop capital', (_) async {
    final content = await source.read(
      file(
        pdfBytes([
          const [
            PdfTestLine(130, 540, 'CHAPTER ONE', 20),
            PdfTestLine(50, 462, 'T', 40),
            PdfTestLine(78, 490, 'HE morning came slowly over the hills, and the whole', 11),
            PdfTestLine(78, 476, 'village lay quiet under a thin and silver mist that no', 11),
            PdfTestLine(78, 462, 'one had expected so late in the spring of that year.', 11),
            PdfTestLine(64, 448, 'Old Martin was the first to rise. He opened the door and', 11),
            PdfTestLine(50, 434, 'looked at the sky for a long while, as was his habit then.', 11),
            PdfTestLine(64, 420, r'\227 No, said the man, and that was all.', 11),
            PdfTestLine(185, 396, '* * *', 11),
            PdfTestLine(50, 372, 'They walked to the river together, past the mill.', 11),
          ],
        ]),
      ),
    );

    final book = pdfBook(content.pages, content.outline, fileName: 'book.pdf');

    expect([for (final paragraph in book.chapters.single.paragraphs) paragraph.join(' ')], [
      'CHAPTER ONE',
      'THE morning came slowly over the hills, and the whole village lay quiet under a thin and silver mist that no one had expected so late in the spring of that year.',
      'Old Martin was the first to rise. He opened the door and looked at the sky for a long while, as was his habit then.',
      '\u2014 No, said the man, and that was all.',
      'They walked to the river together, past the mill.',
    ]);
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
