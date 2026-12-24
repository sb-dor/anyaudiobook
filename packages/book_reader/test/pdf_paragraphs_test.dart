import 'package:book_reader/book_reader.dart';
import 'package:flutter_test/flutter_test.dart';

import 'pdf_pages.dart';

/// The paragraphs of one page with [texts] one under the other.
List<String> page(List<String> texts) => paragraphsOf([
  pageOf([for (final (index, text) in texts.indexed) line(text, 150 + index * pitch)]),
]);

void main() {
  group('hyphens at a line end', () {
    test('stay in a compound the book writes with one elsewhere', () {
      expect(
        page([
          'He is a well-known man, and to-day he is at home to all',
          'who call. She is well-',
          'known too, as everyone can tell you by to-',
          'day, and more is to come to-',
          'morrow.',
        ]).single,
        contains('She is well-known too, as everyone can tell you by to-day'),
      );
    });

    test('go from a word the book writes whole elsewhere', () {
      expect(
        page([
          'There is nothing to say of the matter at all, and no',
          'one could say that there was. It was no-',
          'thing but talk.',
        ]).single,
        contains('It was nothing but talk.'),
      );
    });

    for (final (head, tail) in [
      ('кто', 'то'),
      ('где', 'либо'),
      ('как', 'нибудь'),
      ('сделай', 'ка'),
      ('пойдём', 'ка'),
      ('скажите', 'ка'),
      ('дай', 'ка'),
      ('ну', 'ка'),
      ('на', 'ка'),
      ('во', 'первых'),
      ('во', 'вторых'),
      ('в', 'третьих'),
      ('всё', 'таки'),
      ('все', 'таки'),
      ('кое', 'что'),
      ('из', 'за'),
      ('из', 'под'),
      ('по', 'прежнему'),
      ('по', 'русски'),
    ]) {
      test('stays in $head-$tail', () {
        expect(
          page(['Он долго молчал и смотрел в окно, а потом сказал $head-', '$tail и ушёл.']).single,
          contains('$head-$tail и ушёл'),
        );
      });
    }

    test('goes before "ка" that ends a word', () {
      expect(
        page(['Он долго молчал и смотрел в окно, а потом взял лож-', 'ка и ушёл.']).single,
        contains('ложка и ушёл'),
      );
    });

    test('stays in "во-первых" though the book has the letters as one word', () {
      expect(
        page([
          'Тут написано вопервых, а там сказано всётаки, но во-',
          'первых, это так, а во-вторых, всё-',
          'таки нет.',
        ]).single,
        contains('во-первых, это так, а во-вторых, всё-таки нет'),
      );
    });

    test('goes from any other Russian word', () {
      expect(
        page(['Он долго молчал и смотрел в окно, а потом встал и по-', 'шёл домой.']).single,
        contains('пошёл домой'),
      );
    });
  });

  group('paragraphs', () {
    test('parts lines of dialogue that are one line each', () {
      expect(
        paragraphsOf([
          pageOf([
            line('They stood at the door for a while and then he asked', 150),
            line('“Is that you by your own name?”', 164, left: 54, width: 145),
            line('“He did.”', 178, left: 54, width: 41, height: 7.8),
            line('“Then we are lost,” she said.', 192, left: 54, width: 140),
            line(
              '“All of us, every one of us, and the dog too, and more!”',
              206,
              left: 54,
              width: 266,
            ),
            line('“No.”', 220, left: 54, width: 30, height: 7.8),
          ]),
        ]).skip(1),
        [
          '“Is that you by your own name?”',
          '“He did.”',
          '“Then we are lost,” she said.',
          '“All of us, every one of us, and the dog too, and more!”',
          '“No.”',
        ],
      );
    });

    test('keeps an indented quotation whose lines end sentences', () {
      final paragraphs = paragraphsOf([
        pageOf([
          line('He read the letter to them as it was written:', 150),
          for (var i = 0; i < 3; i++)
            line('we are all well here, and so is the dog.', 164 + i * pitch, left: 70, width: 250),
          line('and so it ends.', 206, left: 70, width: 90),
        ]),
      ]);
      expect(paragraphs, hasLength(2));
    });

    test('ends a paragraph at a row of stars, and starts one after it', () {
      expect(
        paragraphsOf([
          pageOf([
            line('and that was the last that anyone saw of him in', 150),
            line('* * *', 172, left: 166, width: 20, height: 4.5),
            line('Years went by before the story was told again', 190),
          ]),
        ]),
        [
          'and that was the last that anyone saw of him in',
          'Years went by before the story was told again',
        ],
      );
    });
  });

  for (final (name, size) in [('a serif', 10.7), ('a wide sans', 12.9)]) {
    test('a first line indented by less than the size of its type starts a paragraph, $name', () {
      // 10.5-point type; the size is what its ink says.
      final paragraphs = paragraphsOf([
        pageOf([
          for (var i = 0; i < 4; i++) ...[
            line(
              'Now it was the ${'abcd'[i]} of all of the days',
              100 + i * 28,
              left: 48.2,
              width: 271.8,
              size: size,
            ),
            line('and nobody knew of it.', 114 + i * 28, width: 120, size: size),
          ],
        ]),
      ]);
      expect(paragraphs, hasLength(4));
    });
  }

  group('text inset on both sides', () {
    const before = 'She took the letter from the drawer and read it aloud:';
    const after = 'He did not answer her for a long while after that.';

    PdfLine inset(String text, double top, {double indent = 0, double width = 230}) =>
        line(text, top, left: margin + 25 + indent, width: width - indent);

    test('keeps its lines together', () {
      final paragraphs = paragraphsOf([
        pageOf([
          line(before, 100),
          inset('I have been thinking about the house by the water and', 124),
          inset('what you said of it. It was never ours to keep, and we', 138),
          inset('knew that when we came. The boards will not last another', 152),
          inset('winter.', 166, width: 40),
          line(after, 190),
        ]),
      ]);
      expect(paragraphs, [
        before,
        'I have been thinking about the house by the water and what you said of it. It was never ours to keep, and we knew that when we came. The boards will not last another winter.',
        after,
      ]);
    });

    test('keeps its paragraphs when their first lines are indented', () {
      final paragraphs = paragraphsOf([
        pageOf([
          line(before, 100),
          inset('I have been thinking about the house by the water and', 124, indent: 14),
          inset('what you said of it. It was never ours to keep, and we', 138),
          inset('knew that.', 152, width: 60),
          inset('The boards will not last another winter, so come before', 166, indent: 14),
          inset('the frost and help me carry what is worth the carrying', 180),
          inset('up the hill.', 194, width: 70),
          line(after, 218),
        ]),
      ]);
      expect(paragraphs, [
        before,
        'I have been thinking about the house by the water and what you said of it. It was never ours to keep, and we knew that.',
        'The boards will not last another winter, so come before the frost and help me carry what is worth the carrying up the hill.',
        after,
      ]);
    });

    test('is one paragraph across a page', () {
      final paragraphs = paragraphsOf([
        pageOf([
          ...prose(0, top: 100, end: '.'),
          inset('I have been thinking about the house by the water and', 194),
          inset('what you said of it. It was never ours to keep, and we', 208),
        ]),
        pageOf([
          inset('knew that when we came. The boards will not last another', 62),
          inset('winter.', 76, width: 40),
          line(after, 100),
        ]),
      ]);
      expect(
        paragraphs,
        contains(
          'I have been thinking about the house by the water and what you said of it. It was never ours to keep, and we knew that when we came. The boards will not last another winter.',
        ),
      );
    });

    test('keeps the lines of a poem apart', () {
      const poem = [
        'The river runs beneath the hill',
        'And turns the wheel of the old mill,',
        'The night comes down on field and town',
        'And no one walks the winding down.',
      ];
      final paragraphs = paragraphsOf([
        pageOf([
          line(before, 100),
          for (final (i, verse) in poem.indexed) inset(verse, 124 + i * pitch, width: 170),
          line(after, 190),
        ]),
      ]);
      expect(paragraphs, [before, ...poem, after]);
    });
  });

  group('a quotation under lines indented far', () {
    const quote = [
      'I have been thinking about the house by the water and',
      'what you said of it. It was never ours to keep, and we',
      'knew that when we came.',
    ];

    test('keeps its lines together, and its signature apart', () {
      final paragraphs = paragraphsOf([
        pageOf([
          line(
            'She took the letter from the drawer and read it to them',
            100,
            left: 76,
            width: 244,
          ),
          line('without once looking up:', 114, width: 140),
          line(quote[0], 138, left: 65, width: 230),
          line(quote[1], 152, left: 65, width: 230),
          line(quote[2], 166, left: 65, width: 130),
          line('Your Anna', 180, left: 260, width: 60),
          line('He did not answer her for a long while after that, and', 204, left: 76, width: 244),
          line('nobody else would.', 218, width: 110),
        ]),
      ]);
      expect(paragraphs, [
        'She took the letter from the drawer and read it to them without once looking up:',
        quote.join(' '),
        'Your Anna',
        'He did not answer her for a long while after that, and nobody else would.',
      ]);
    });

    test('takes in no short lines indented as far before it or after it', () {
      final paragraphs = paragraphsOf([
        pageOf([
          line('They had come a long way to hear it from her own lips,', 72, left: 76, width: 244),
          line('every word.', 86, width: 80),
          line('“There it is,” he said.', 100, left: 76, width: 130),
          line('She took the letter and read it aloud:', 114, left: 76, width: 180),
          line(quote[0], 128, left: 76, width: 208),
          line(quote[1], 142, left: 76, width: 208),
          line(quote[2], 156, left: 76, width: 130),
          line('“And then?”', 170, left: 76, width: 60),
          line('“Nothing more.”', 184, left: 76, width: 80),
          line('He did not answer her for a while.', 198, left: 76, width: 180),
        ]),
      ]);
      expect(paragraphs.skip(1).take(5), [
        '“There it is,” he said.',
        'She took the letter and read it aloud:',
        quote.join(' '),
        '“And then?”',
        '“Nothing more.”',
      ]);
    });

    test('takes its margin from most of its lines', () {
      final paragraphs = paragraphsOf([
        pageOf([
          line('He read it to them:', 100, width: 140),
          line(quote[0], 124, left: 65, width: 230),
          line(quote[1], 138, left: 65, width: 230),
          line('and then some more of the same was said there and', 152, left: 65, width: 230),
          line(quote[2], 166, left: 65, width: 130),
          line('— so it was.', 180, left: 72, width: 70),
          line('He did not answer her for a long while after that.', 204, left: 76, width: 244),
        ]),
      ]);
      expect(paragraphs[1], startsWith('${quote[0]} ${quote[1]} and then'));
    });
  });

  group('a footnote', () {
    List<PdfPageLines> book(String last, String next) => [
      pageOf([
        line('They walked to the river together, past the mill, and it', 410),
        line('was there that the stranger waited, with a letter which', 424),
        line(last, 438),
        line(
          '1 A letter of this kind was sealed and never read by',
          468.4,
          width: 194,
          height: 7.3,
          size: 8,
        ),
        line('the one who carried it.', 478.4, width: 71, height: 5.7, size: 8),
      ]),
      pageOf([line(next, 62), line('turned it over.', 76, width: 70)]),
    ];

    const note = '1 A letter of this kind was sealed and never read by the one who carried it.';

    test('is read after the paragraph that crosses its page', () {
      final paragraphs = paragraphsOf(
        book('he had carried for many days across the whole of the', 'country. Martin'),
      );
      expect(paragraphs, hasLength(2));
      expect(paragraphs.first, endsWith('the whole of the country. Martin turned it over.'));
      expect(paragraphs.last, note);
    });

    test('takes no hyphen from the text', () {
      final paragraphs = paragraphsOf(
        book('he had carried for many days across the whole of the coun-', 'try. Martin'),
      );
      expect(paragraphs.first, contains('the whole of the country.'));
      expect(paragraphs.last, note);
    });

    test('is found by its mark in type only a little smaller', () {
      final paragraphs = paragraphsOf([
        pageOf([
          line('They walked to the river together, past the mill, and', 410),
          line('the stranger waited there with a letter for the whole', 424),
          line('1 A kind of letter that was sealed with wax and was', 456, height: 8.6, size: 9.4),
          line('not read by the one who carried it.', 467, width: 160, height: 8.6, size: 9.4),
        ]),
        pageOf([line('village to hear. Martin turned it over.', 62)]),
      ]);
      expect(paragraphs, [
        'They walked to the river together, past the mill, and the stranger waited there with a letter for the whole village to hear. Martin turned it over.',
        '1 A kind of letter that was sealed with wax and was not read by the one who carried it.',
      ]);
    });

    for (final (name, last, height, size) in [
      // The sizes that Helvetica's ink gives: 9 points of low letters, then of tall ones.
      ('few and tall letters', 'к ним.', 9.0, 11.4),
      ('only a year', '1914.', 6.5, 9.7),
    ]) {
      test('is found though its last line has $name', () {
        final paragraphs = paragraphsOf([
          pageOf([
            line('They walked to the river together, past the mill, and', 410, size: 12),
            line('the stranger waited there with a letter for the whole', 424, size: 12),
            line('1 Никто из них не знал об этом, и письмо так и', 456, height: 8.6, size: 10.3),
            line('лежало в ящике стола, пока снова не пришли', 467, height: 8.6, size: 10.3),
            line(last, 478, width: 30, height: height, size: size),
          ]),
          pageOf([line('village to hear. Martin turned it over.', 62, size: 12)]),
        ]);
        expect(paragraphs, [
          'They walked to the river together, past the mill, and the stranger waited there with a letter for the whole village to hear. Martin turned it over.',
          '1 Никто из них не знал об этом, и письмо так и лежало в ящике стола, пока снова не пришли $last',
        ]);
      });
    }

    test('is found though the second of its two lines has few and tall letters', () {
      final paragraphs = paragraphsOf([
        pageOf([
          line('They walked to the river together, past the mill, and', 410, size: 12),
          line('the stranger waited there with a letter for the whole', 424, size: 12),
          line('1 Никто из них не знал об этом и не искал у', 456, height: 8.6, size: 10.3),
          line('реки.', 467, width: 24, height: 7, size: 10.9),
        ]),
        pageOf([line('village to hear. Martin turned it over.', 62, size: 12)]),
      ]);
      expect(paragraphs.last, '1 Никто из них не знал об этом и не искал у реки.');
    });

    test('is found above a number as large as the text', () {
      final paragraphs = paragraphsOf([
        pageOf([
          line('It was the first warm day of the year, so in the end', 382),
          line('nobody stayed at home.', 396, width: 120),
          line('They walked to the river together, past the mill, and', 410, left: 54, width: 266),
          line('the stranger waited there with a letter for the whole', 424),
          line('1 A kind of letter.', 456, width: 100, height: 8.6, size: 9),
          line('77', 504, left: 178, width: 12, height: 7.4, size: 11),
        ]),
        pageOf([line('village to hear. Martin turned it over.', 62)]),
      ]);
      expect(paragraphs[1], endsWith('for the whole village to hear. Martin turned it over.'));
    });

    test('is not a letter in small type that starts low and runs over', () {
      final paragraphs = paragraphsOf([
        pageOf([
          line('She unfolded the paper and read what it said to them.', 382),
          line('Dear friends, I write to you from the far side of', 420, height: 8.2, size: 9),
          line('the mountains, where the snow has not yet gone from', 431, height: 8.2, size: 9),
          line('the passes and the mules will not go. We are all', 442, height: 8.2, size: 9),
        ]),
        pageOf([
          line('well, and wait for the spring to open the road home', 62, height: 8.2, size: 9),
          line('to you. Think of us.', 73, width: 110, height: 8.2, size: 9),
          line('Nobody said a word when she had done with it.', 110),
        ]),
      ]);
      expect(paragraphs, [
        'She unfolded the paper and read what it said to them.',
        'Dear friends, I write to you from the far side of the mountains, where the snow has not yet gone from the passes and the mules will not go. We are all well, and wait for the spring to open the road home to you. Think of us.',
        'Nobody said a word when she had done with it.',
      ]);
    });

    test('is found by its mark though a raised mark makes its box as high as the text', () {
      final paragraphs = paragraphsOf([
        pageOf([
          line('They walked to the river together, past the mill, and', 410),
          line('the stranger waited there with a letter for the whole', 424),
          line('1 A kind of letter that was sealed with wax and was', 456, size: 9),
          line('not read by the one who carried it.', 467, width: 160, height: 8.6, size: 9),
        ]),
        pageOf([line('village to hear. Martin turned it over.', 62)]),
      ]);
      expect(paragraphs.first, endsWith('for the whole village to hear. Martin turned it over.'));
    });

    for (final mark in ['[1]', '¹']) {
      test('is found by the mark "$mark"', () {
        final paragraphs = paragraphsOf([
          pageOf([
            line('They walked to the river together, past the mill, and', 410),
            line('the stranger waited there with a letter for the whole', 424),
            line('$mark A kind of letter.', 456, width: 100, height: 8.6, size: 9),
          ]),
          pageOf([line('village to hear. Martin turned it over.', 62)]),
        ]);
        expect(paragraphs.last, '$mark A kind of letter.');
      });
    }

    for (final date in ['12 June 1914.', '12 июня 1914 г.']) {
      test('is not the date "$date" under a letter', () {
        final paragraphs = paragraphsOf([
          pageOf([
            line('We are all well and wait for the spring to come to us', 410),
            line('and open the road home', 424, width: 150),
            line(date, 456, left: 180, width: 100, height: 8.6, size: 9),
          ]),
          pageOf([line('Nobody said a word when she had done with it.', 62)]),
        ]);
        expect(paragraphs[1], startsWith(date));
      });
    }

    test('without a mark is found though the next page opens with a line of low letters', () {
      final paragraphs = paragraphsOf([
        pageOf([
          line('They walked to the river together, past the mill, and', 410),
          line('the stranger waited there with a letter for the whole', 424),
          line('This was the old mill, which burnt down in the winter', 456, height: 7.3, size: 8),
          line('of that year and was never built again.', 466, width: 140, height: 7.3, size: 8),
        ]),
        pageOf([
          line('summer. Martin ran over to see us now,', 62, height: 7.8),
          line('as was his way.', 76, width: 90),
        ]),
      ]);
      expect(paragraphs.first, contains('for the whole summer. Martin'));
    });

    test('is not a short last line in low letters', () {
      final paragraphs = paragraphsOf([
        pageOf([
          line('It was a long day and the sun was low over the', 410),
          line('sea as never', 446, width: 60, height: 5.3),
        ]),
      ]);
      expect(paragraphs.last, 'sea as never');
    });
  });
}
