import 'package:book_reader/book_reader.dart';
import 'package:flutter_test/flutter_test.dart';

import 'book_files.dart';

/// Lines are 10 high, 14 apart, from the left margin, on a page of 400 by 600.
const double margin = 50;
const double pitch = 14;
const double full = 300;

PdfLine line(
  String text,
  double top, {
  double left = margin,
  double width = full,
  double height = 10,
  double? size,
}) => PdfLine(
  text: text,
  left: left,
  top: top,
  width: width,
  height: height,
  size: size ?? (text.contains(RegExp(r'\p{L}', unicode: true)) ? 11 : null),
);

PdfPageLines pageOf(List<PdfLine> lines) => PdfPageLines(width: 400, height: 600, lines: lines);

/// A page of [texts], one under the other from [top].
PdfPageLines textPage(List<String> texts, {double top = 100}) =>
    pageOf([for (final (index, text) in texts.indexed) line(text, top + index * pitch)]);

BookText read(
  List<PdfPageLines> pages, {
  List<PdfOutlineEntry> outline = const [],
  String? title,
  String? author,
}) => pdfBook(pages, outline, fileName: 'story.pdf', title: title, author: author);

List<String> paragraphs(ChapterText chapter) => [
  for (final paragraph in chapter.paragraphs) paragraph.join(' '),
];

List<String> textOf(BookText book) => [for (final chapter in book.chapters) ...paragraphs(chapter)];

/// A sentence of its own on each page, so that no line repeats.
String body(int page) =>
    'The ${const ['first', 'second', 'third', 'fourth', 'fifth', 'sixth', 'seventh', 'eighth', 'ninth', 'tenth'][page]} page tells its own story.';

/// Ten pages with [header] and [footer] around one line each.
List<PdfPageLines> framed(String? Function(int) header, String? Function(int) footer) => [
  for (var i = 0; i < 10; i++)
    pageOf([
      if (header(i) case final String text) line(text, 30, left: 150, width: 100),
      line(body(i), 300),
      if (footer(i) case final String text) line(text, 560, left: 190, width: 20),
    ]),
];

final List<String> bodies = [for (var i = 0; i < 10; i++) body(i)];

void main() {
  group('PDF', () {
    test('joins a word split by a hyphen at a line end', () {
      final book = read([
        textPage(['He was re-', 'markable. Yes.', 'Then he went home to sleep.']),
      ]);
      expect(sentencesOf(book.chapters.single), [
        'He was remarkable.',
        'Yes.',
        'Then he went home to sleep.',
      ]);
    });

    test('keeps the hyphen before a capital or a digit, and always joins a soft one', () {
      final book = read([
        textPage([
          'They had all of them been very well-',
          'Known in the town since the COVID-',
          '19 days, and they were not for-',
          'gotten. It was extra\u00AD',
          'Ordinary, a word to say - ',
          'and he said it aloud.',
        ]),
      ]);
      expect(sentencesOf(book.chapters.single), [
        'They had all of them been very well-Known in the town since the COVID-19 days, and they were not forgotten.',
        'It was extraOrdinary, a word to say - and he said it aloud.',
      ]);
    });

    test('starts a paragraph after a gap over 1.5 line heights', () {
      final book = read([
        pageOf([
          line('The first paragraph has a line', 100),
          line('and another one', 114),
          line('and a third one', 128),
          line('The second stands apart', 156),
          line('and goes on', 170),
        ]),
      ]);
      expect(paragraphs(book.chapters.single), [
        'The first paragraph has a line and another one and a third one',
        'The second stands apart and goes on',
      ]);
    });

    test('starts a paragraph at an indented line, without a gap', () {
      final book = read([
        pageOf([
          line('It was a long day and the sun was low over the', 100),
          line('hills when they came home.', 114, width: 150),
          line('The next morning was cold and grey, and nobody', 128, left: 65, width: 285),
          line('wanted to get up.', 142, width: 90),
          line('"No."', 156, left: 65, width: 40),
          line('"Yes."', 170, left: 65, width: 40),
        ]),
      ]);
      expect(paragraphs(book.chapters.single), [
        'It was a long day and the sun was low over the hills when they came home.',
        'The next morning was cold and grey, and nobody wanted to get up.',
        '"No."',
        '"Yes."',
      ]);
    });

    test('keeps an indented block, and a paragraph that crosses a page, whole', () {
      final book = read([
        pageOf([
          line('He read the letter to them as it was written:', 100),
          line('we are all well here and hope that you are', 114, left: 70, width: 280),
          line('well too, and that the winter is kind to you', 128, left: 70, width: 280),
          line('and yours, and that the harvest was not as', 142, left: 70, width: 280),
        ]),
        textPage(['bad as we had heard it was.']),
      ]);
      expect(paragraphs(book.chapters.single), [
        'He read the letter to them as it was written:',
        'we are all well here and hope that you are well too, and that the winter is kind to you and yours, and that the harvest was not as bad as we had heard it was.',
      ]);
    });

    test('ends a paragraph at a page end after a short line that ends a sentence', () {
      final book = read([
        pageOf([
          line('It was a long day and the sun was low over the', 100),
          line('hills.', 114, width: 40),
        ]),
        textPage(['The next morning was cold and grey.']),
      ]);
      expect(paragraphs(book.chapters.single), hasLength(2));
    });

    test('drops running headers and page numbers found on most pages', () {
      final book = read(
        framed((i) => i < 8 ? 'SHERLOCK HOLMES' : null, (i) => i < 8 ? '${i + 1}' : null),
      );
      expect(textOf(book).join(' '), bodies.join(' '));
    });

    for (final (name, number) in [
      ('between dashes', (int i) => '— ${i + 12} —'),
      ('beside a title', (int i) => '${i + 12} | A Study in Scarlet'),
      ('after a title', (int i) => 'A Study in Scarlet | ${i + 12}'),
      (
        'in Roman figures',
        (int i) => const [
          'i', 'ii', 'iii', 'iv', 'v', 'vi', 'vii', 'viii', 'ix', 'x', //
        ][i],
      ),
    ]) {
      test('drops page numbers $name', () {
        final book = read(framed((i) => null, number));
        expect(textOf(book).join(' '), bodies.join(' '));
      });
    }

    test('drops headers that differ on even and odd pages, not on the first pages', () {
      final book = read(
        framed((i) {
          if (i < 3) return null;
          return i.isEven ? 'SHERLOCK HOLMES' : 'A STUDY IN SCARLET';
        }, (i) => null),
      );
      expect(textOf(book).join(' '), bodies.join(' '));
    });

    test('drops the running head of a chapter, on a few pages in a row', () {
      final book = read([
        ...framed((i) => i < 4 ? 'THE FIRST CHAPTER' : null, (i) => null),
        ...framed((i) => null, (i) => null),
      ]);
      expect(textOf(book).join(' '), isNot(contains('THE FIRST CHAPTER')));
    });

    test('drops a header made of two runs, and a page number under it', () {
      final book = read([
        for (var i = 0; i < 10; i++)
          pageOf([
            line('Sherlock Holmes', 30, width: 100),
            line('${i + 1}', 30, left: 340, width: 10),
            line('— ${i + 1} —', 46, left: 190, width: 20),
            line(body(i), 300),
          ]),
      ]);
      expect(textOf(book).join(' '), bodies.join(' '));
    });

    test('keeps headings that only look alike, and lines that repeat within a page', () {
      final book = read([
        for (var i = 0; i < 6; i++)
          pageOf([
            if (i.isEven) line('Part ${i ~/ 2 + 1}', 40, left: 150, width: 100),
            line('Again and again.', 300, width: 100),
            line(body(i), 330),
          ]),
      ]);
      final text = textOf(book).join(' ');
      expect(text, contains('Part 1'));
      expect(text, contains('Part 3'));
      expect('Again and again.'.allMatches(text), hasLength(6));
    });

    test('reads two columns left first, then right, around a line across both', () {
      final book = read([
        pageOf([
          line('A title across both of the columns of the page', 60),
          for (var i = 0; i < 4; i++) ...[
            line('right $i', 100 + i * pitch, left: 215, width: 135),
            line('left $i', 100 + i * pitch, width: 135),
          ],
          line('A closing line across both of the columns', 200),
        ]),
      ]);
      expect(
        textOf(book).join(' '),
        'A title across both of the columns of the page left 0 left 1 left 2 left 3 right 0 right 1 right 2 right 3 A closing line across both of the columns',
      );
    });

    test('takes lines given out of order, and pieces of one line, from the top and left', () {
      final book = read([
        pageOf([
          line('and this is its second line.', 114),
          line('its first line,', 100, left: 200, width: 150),
          line('This paragraph has', 100, width: 140),
        ]),
      ]);
      expect(textOf(book), ['This paragraph has its first line, and this is its second line.']);
    });

    test('takes chapters from the outline, in page order, past the end left out', () {
      final book = read(
        [
          textPage(['A foreword before any chapter.']),
          textPage(['The Start', 'It all began one day.']),
          textPage(['It went on for a long while.']),
          textPage(['And then it was all over.']),
        ],
        outline: const [
          PdfOutlineEntry(title: 'The End', page: 3),
          PdfOutlineEntry(title: 'The Start', page: 1),
          PdfOutlineEntry(title: 'Missing', page: 9),
          PdfOutlineEntry(title: 'Nowhere', page: -1),
        ],
        title: 'A Story',
        author: 'A Writer',
      );
      expect(book.title, 'A Story');
      expect(book.author, 'A Writer');
      expect(titles(book), ['A Story', 'The Start', 'The End']);
      expect(sentencesOf(book.chapters[1]), [
        'The Start',
        'It all began one day.',
        'It went on for a long while.',
      ]);
      expect(paragraphs(book.chapters[2]), ['The End', 'And then it was all over.']);
    });

    test('cuts a page with several chapters at their headings', () {
      final book = read(
        [
          textPage(['One', 'The first of them.', 'Two', 'The second of them.']),
        ],
        outline: const [
          PdfOutlineEntry(title: 'One', page: 0),
          PdfOutlineEntry(title: 'Two', page: 0),
        ],
      );
      expect(titles(book), ['One', 'Two']);
      expect(paragraphs(book.chapters[0]), ['One', 'The first of them.']);
      expect(paragraphs(book.chapters[1]), ['Two', 'The second of them.']);
    });

    test('keeps one of several chapters on a page without their headings', () {
      final book = read(
        [
          textPage(['Nothing here says where a chapter starts.']),
        ],
        outline: const [
          PdfOutlineEntry(title: 'One', page: 0),
          PdfOutlineEntry(title: 'Two', page: 0),
        ],
      );
      expect(titles(book), ['One']);
    });

    test('reads the top level of a nested outline, past a single wrapping line', () {
      final book = read(
        [
          textPage(['The first of them, at some length.']),
          textPage(['The second of them, at some length.']),
        ],
        outline: const [
          PdfOutlineEntry(
            title: 'A Story',
            page: 0,
            entries: [
              PdfOutlineEntry(
                title: 'One',
                page: 0,
                entries: [PdfOutlineEntry(title: 'A section', page: 1)],
              ),
              PdfOutlineEntry(title: 'Two', page: 1),
            ],
          ),
        ],
      );
      expect(titles(book), ['One', 'Two']);
    });

    test('reads a very long part of the outline by its chapters', () {
      final long = [for (var i = 0; i < 30; i++) 'It went on and on, without an end in sight.'];
      final book = read(
        [
          textPage(['A short part.']),
          textPage(['The first chapter of the long part.']),
          for (var i = 0; i < 70; i++) textPage(long),
          textPage(['The second chapter of the long part.']),
        ],
        outline: const [
          PdfOutlineEntry(
            title: 'Short',
            page: 0,
            entries: [PdfOutlineEntry(title: 'A section', page: 0)],
          ),
          PdfOutlineEntry(
            title: 'Long',
            page: 1,
            entries: [PdfOutlineEntry(title: 'Its end', page: 72)],
          ),
        ],
      );
      expect(titles(book), ['Short', 'Long', 'Its end']);
    });

    test('is one chapter without an outline, blank pages or not', () {
      final book = read([
        pageOf([]),
        textPage([
          'A story of one chapter and no more than that.',
          'It is told on the only page with any words.',
        ]),
        pageOf([line('   ', 100)]),
      ]);
      expect(titles(book), ['story']);
      expect(book.chapters.single.titleSpoken, isFalse);
    });

    test('takes pages with few letters for photos of pages', () {
      expect(
        () => read([
          for (var i = 0; i < 10; i++) textPage(['abcde']),
        ]),
        throwsProblem(BookProblem.photosOfPages),
      );
    });

    test('counts the letters over all pages', () {
      final book = read([
        pageOf([]),
        textPage(['Forty letters are enough for two pages.', 'And some more of them.']),
      ]);
      expect(book.chapters, hasLength(1));
    });

    test('has no text when there is no page', () {
      expect(() => read([]), throwsProblem(BookProblem.noText));
    });
  });
}
