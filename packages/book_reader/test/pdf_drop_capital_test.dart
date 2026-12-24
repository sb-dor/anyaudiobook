import 'package:flutter_test/flutter_test.dart';

import 'pdf_pages.dart';

/// A chapter's first page: [first] is the line that PDFium gives for the drop capital.
List<String> opening(List<String> words, {bool apart = false, String? more}) {
  final [capital, rest] = words;
  return paragraphsOf([
    pageOf([
      heading('CHAPTER ONE', top: 66),
      if (apart) ...[
        line(capital, 132.4, left: 41, width: 24, height: 31.6),
        line(rest, 132.6, left: 68, width: 252),
      ] else
        line('$capital $rest', 132.4, left: 41, width: 279, height: 31.6),
      line('village lay quiet under a thin and silver mist that no', 146.4, left: 68, width: 252),
      line('one had expected so late in the spring of that year.', 160.4, left: 68, width: 252),
      line('Old Martin was the first to rise. It was in the dark and', 174.4, left: 54, width: 266),
      line('he was all there was to it, as a man of his years is.', 188.4, width: 250),
      if (more != null) line(more, 216, left: 54, width: 250),
    ]),
  ]);
}

void main() {
  const rest =
      'village lay quiet under a thin and silver mist that no one had expected so late in the '
      'spring of that year.';
  const next =
      'Old Martin was the first to rise. It was in the dark and he was all there was to it, as a '
      'man of his years is.';

  test('a drop capital that starts lower than its first line is read with its word', () {
    final paragraphs = paragraphsOf([
      pageOf([
        line('T', 109, left: 51, width: 23, height: 29),
        line('HE morning came slowly over the hills, and the', 102, left: 79, width: 241),
        line('village lay quiet under a thin and silver mist that', 116, left: 78, width: 242),
        line('one had expected so late in the spring of that year.', 130, left: 78, width: 242),
        line('Old Martin was the first to rise, as was his habit.', 144, left: 65, width: 256),
      ]),
    ]);
    expect(paragraphs, [
      'THE morning came slowly over the hills, and the village lay quiet under a thin and silver mist that one had expected so late in the spring of that year.',
      'Old Martin was the first to rise, as was his habit.',
    ]);
  });

  test('the last line beside a drop capital may start just above its foot, and be short', () {
    final paragraphs = paragraphsOf([
      pageOf([
        line(
          'T HE morning came slowly over the hills, and',
          132.4,
          left: 41,
          width: 279,
          height: 31.6,
        ),
        line('village lay quiet under a thin mist that no', 146.4, left: 68, width: 226),
        line('one had expected so late in the spring.', 160.4, left: 68, width: 219),
        line('Old Martin was the first to rise that day.', 174.4, left: 54, width: 266),
      ]),
    ]);
    expect(paragraphs, [
      'THE morning came slowly over the hills, and village lay quiet under a thin mist that no one had expected so late in the spring.',
      'Old Martin was the first to rise that day.',
    ]);
  });

  for (final (capital, rest) in [
    ('И', 'тогда все встали и долго молчали, глядя в окно,'),
    ('С', 'утра шёл дождь, и никто не вышел из дома в этот'),
  ]) {
    test('leaves $capital a word when the book writes the next one and never the two as one', () {
      final said = rest.split(' ').first;
      expect(
        opening([capital, rest], apart: false, more: 'И вот опять $said, и снова $said.')[1],
        startsWith('$capital ${rest.split(' ').first}'),
      );
    });
  }

  for (final (capital, rest, word) in [
    ('В', 'есной снег сошёл рано, и никто не ждал такой поры,', 'Весной'),
    ('I', 't was in the winter, and nobody had looked for it,', 'It'),
    ('A', 'lice went down to the river before anyone had risen,', 'Alice'),
  ]) {
    test('makes one word of $capital and the rest when neither is known', () {
      expect(opening([capital, rest], apart: false)[1], startsWith('$word '));
    });
  }

  for (final (name, alone) in [('one line', false), ('a piece of its own', true)]) {
    test('reads a raised capital on $name as part of its first line', () {
      final paragraphs = paragraphsOf([
        pageOf([
          if (alone) ...[
            line('T', 86, width: 14, height: 22),
            line('he morning came slowly over the hills, and', 98, left: 55, width: 265),
          ] else
            line('T he morning came slowly over the hills, and', 86, height: 22),
          line('the village lay quiet under a thin mist that no', pitch * 8),
          line('one had expected so late in the spring.', pitch * 9, width: 200),
        ]),
      ]);
      expect(paragraphs, [
        'The morning came slowly over the hills, and the village lay quiet under a thin mist that no one had expected so late in the spring.',
      ]);
    });
  }

  for (final (name, apart) in [('one line with', false), ('a piece beside', true)]) {
    group('a drop capital given as $name its first line', () {
      test('is read with its word, the lines beside it in their order', () {
        expect(opening(['T', 'HE morning came over the hills, and the'], apart: apart), [
          'CHAPTER ONE',
          'THE morning came over the hills, and the $rest',
          next,
        ]);
      });

      test('is a word of its own when the rest is one too', () {
        expect(
          opening(['I', 'was born in a house by the river, where the'], apart: apart)[1],
          startsWith('I was born in a house'),
        );
      });

      test('is the start of a word when the two make one the book has', () {
        expect(
          opening(['I', 't happened in the winter, when all the'], apart: apart)[1],
          startsWith('It happened in the winter'),
        );
      });
    });
  }
}
