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
            if (i == 0) line('THE SEA', 70, width: 60, height: 7) else head('THE SEA'),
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

    test('keeps a footnote whose number is that of its page', () {
      final text = textOfPages([
        for (var i = 0; i < 6; i++)
          pageOf([
            ...prose(i),
            line('${i + 1} See what was said of this before.', 470, width: 180, height: 7.3),
            folio('${i + 1}'),
          ]),
      ]);
      expect('See what was said'.allMatches(text), hasLength(6));
    });
  });
}
