import 'package:book_reader/book_reader.dart';
import 'package:flutter_test/flutter_test.dart';

import 'pdf_pages.dart';

void main() {
  group('running rows', () {
    test('drops the numbers that only the pages that open a chapter have', () {
      final text = textOfPages([
        for (var i = 0; i < 15; i++) pageOf([...prose(i), if (i % 6 == 0) folio('${i + 3}')]),
      ]);
      expect(text, isNot(matches(RegExp(r'\d'))));
    });

    test('drops the number beside the head of each short chapter', () {
      final text = textOfPages([
        for (var i = 0; i < 12; i++)
          pageOf([if (i.isEven) head('${i + 1} The ${'abcdef'[i ~/ 2]} of it'), ...prose(i)]),
      ]);
      expect(text, isNot(contains('of it')));
    });

    test('drops a head that ends with a number, where numbers stand in that place', () {
      final text = textOfPages([
        for (var i = 0; i < 12; i++)
          pageOf([
            head(i.isEven ? '${i + 1} | The Book' : 'Part ${'abcdef'[i ~/ 2]} ${i + 1}'),
            ...prose(i),
          ]),
      ]);
      expect(text, isNot(contains('Part')));
      expect(text, isNot(contains('Book')));
    });

    test('drops the head of one side when chapters are short', () {
      final text = textOfPages([
        for (var i = 0; i < 20; i++)
          pageOf([if (i.isEven && i % 6 != 0) head('THE LONG ROAD'), ...prose(i)]),
      ]);
      expect(text, isNot(contains('ROAD')));
    });

    test('keeps a heading that says what the running head says', () {
      final paragraphs = paragraphsOf([
        for (var i = 0; i < 10; i++)
          pageOf([if (i == 0) heading('THE SEA') else head('THE SEA'), ...prose(i)]),
      ]);
      expect(paragraphs.first, 'THE SEA');
      expect('THE SEA'.allMatches(paragraphs.join(' ')), hasLength(1));
    });

    test('keeps a heading lower than the running head that says the same', () {
      final text = textOfPages([
        for (var i = 0; i < 10; i++)
          pageOf([
            if (i == 0) line('THE SEA', 70, width: 60, height: 7, size: 9) else head('THE SEA'),
            ...prose(i),
          ]),
      ]);
      expect('THE SEA'.allMatches(text), hasLength(1));
    });

    for (final (name, numbers) in [('without', false), ('with', true)]) {
      test('keeps numbered headings on pages in a row, $name page numbers', () {
        final text = textOfPages([
          for (var i = 0; i < 6; i++)
            pageOf([
              line('Letter ${i + 1}', 62, width: 50, height: 8),
              // A letter ends before the next begins.
              ...prose(i, end: '.'),
              if (numbers) folio('${i + 1}'),
            ]),
        ]);
        expect('Letter'.allMatches(text), hasLength(6));
      });
    }

    for (final (name, foot) in <(String, String Function(int))>[
      ('a label', (i) => 'Page ${i + 3}'),
      ('a label and the count', (i) => 'Page ${i + 3} of 240'),
      ('a Russian label', (i) => 'стр. ${i + 3}'),
      ('the title', (i) => 'The Green Door ${i + 3}'),
      ('the count alone', (i) => '${i + 3} of 240'),
    ]) {
      test('drops a page number that always stands with $name', () {
        final text = textOfPages([
          for (var i = 0; i < 6; i++)
            pageOf([...prose(i), line(foot(i), 504, left: 150, width: 60, height: 8)]),
        ]);
        expect(text, isNot(matches(RegExp(r'\d'))));
      });
    }

    test('drops the title and number that stand on one side only', () {
      final text = textOfPages([
        for (var i = 0; i < 10; i++)
          pageOf([if (i.isOdd) head('The Green Door ${i + 1}'), ...prose(i)]),
      ]);
      expect(text, isNot(contains('Green')));
    });

    test('keeps a short note without a full stop, numbered as its page is', () {
      final text = textOfPages([
        for (var i = 0; i < 6; i++)
          pageOf([
            ...prose(i),
            line('${i + 1} A kind of ferry ${'abcdef'[i]}', 470, width: 90, height: 8),
            folio('${i + 1}'),
          ]),
      ]);
      expect('A kind of ferry'.allMatches(text), hasLength(6));
    });

    test('keeps such a note where the pages have no numbers', () {
      final text = textOfPages([
        for (var i = 0; i < 6; i++)
          pageOf([...prose(i), line('${i + 1} Ferry ${'abcdef'[i]}', 470, width: 60, height: 8)]),
      ]);
      expect('Ferry'.allMatches(text), hasLength(6));
    });

    test('drops the title of a chapter and its number, with low letters and without', () {
      // "The Storm" is lower ink than "The Long Way Going" in the same type.
      const titles = [('The Storm', 6.0), ('The Long Way Going', 7.8), ('Весна', 5.2)];
      final text = textOfPages([
        for (var i = 0; i < 12; i++)
          pageOf([
            if (i % 4 == 0)
              heading(titles[i ~/ 4].$1)
            else
              line(
                '${titles[i ~/ 4].$1} ${i + 1}',
                28.9,
                width: 90,
                height: titles[i ~/ 4].$2,
                size: 9,
              ),
            ...prose(i),
          ]),
      ]);
      for (final (title, _) in titles) {
        expect(title.allMatches(text), hasLength(1));
      }
    });

    for (final word in ['Letter', 'Письмо']) {
      test('keeps headings "$word 1" on pages whose letters are signed without a stop', () {
        final text = textOfPages([
          for (var i = 0; i < 6; i++)
            pageOf([
              line('$word ${i + 1}', 62, width: 50, height: 8),
              ...prose(i, end: '.'),
              line('Your Anna', 250, left: 260, width: 60),
            ]),
        ]);
        expect(word.allMatches(text), hasLength(6));
      });
    }

    test('keeps a heading larger than the text though the page before ends in its sentence', () {
      final text = textOfPages([
        for (var i = 0; i < 6; i++)
          pageOf([line('Letter ${i + 1}', 62, width: 60, height: 9, size: 13), ...prose(i)]),
      ]);
      expect('Letter'.allMatches(text), hasLength(6));
    });

    test('drops a number in the middle of a foot whose rest is that of the other pages', () {
      final text = textOfPages([
        for (var i = 0; i < 6; i++)
          pageOf([
            ...prose(i),
            line('Page ${i + 3} | The Green Door', 504, left: 100, width: 140, height: 8),
          ]),
      ]);
      expect(text, isNot(contains('Green')));
    });

    test('keeps a footnote whose number is that of its page', () {
      final text = textOfPages([
        for (var i = 0; i < 6; i++)
          pageOf([
            ...prose(i),
            line(
              '${i + 1} See what was said of this before.',
              470,
              width: 180,
              height: 7.3,
              size: 8,
            ),
            folio('${i + 1}'),
          ]),
      ]);
      expect('See what was said'.allMatches(text), hasLength(6));
    });

    for (final (name, numbers) in [('with', true), ('without', false)]) {
      test('keeps the numerals of chapters of one page in large type, $name page numbers', () {
        final paragraphs = paragraphsOf([
          for (var i = 0; i < 9; i++)
            pageOf([
              line('${i + 1}', 60, left: 170, width: 12, height: 16, size: 24),
              ...prose(i, end: '.'),
              if (numbers) line('${i + 1}', 504, left: 178, width: 6, height: 6.1, size: 9),
            ]),
        ]);
        expect(paragraphs.where((text) => RegExp(r'^\d$').hasMatch(text)), [
          for (var i = 0; i < 9; i++) '${i + 1}',
        ]);
      });
    }

    for (final (place, top) in [('foot', 500.0), ('top', 30.0)]) {
      test('drops page numbers at the $place in type larger than the text', () {
        final text = textOfPages([
          for (var i = 0; i < 9; i++)
            pageOf([...prose(i), line('${i + 1}', top, left: 176, width: 9, height: 10, size: 15)]),
        ]);
        expect(text, isNot(matches(RegExp(r'\d'))));
      });
    }

    test('drops a head with a number where the page numbers have low digits', () {
      // Old-style digits: "10" is as low as "x", "14" is not.
      PdfLine number(int number) {
        final (height, size) = '$number'.contains(RegExp('[3-9]')) ? (6.2, 9.0) : (4.3, 6.4);
        return line('$number', 28.9, left: 300, width: 9, height: height, size: size);
      }

      final text = textOfPages([
        for (var i = 0; i < 14; i++)
          pageOf([
            if (i.isEven) number(i + 10) else head('Part ${'abcdefg'[i ~/ 2]} ${i + 10}'),
            ...prose(i),
          ]),
      ]);
      expect(text, isNot(contains('Part')));
    });
  });
}
