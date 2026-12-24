import 'package:book_reader/book_reader.dart';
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

/// The ink of a face in shares of the size of its type, and what the app takes the size for.
typedef Face = ({double capital, double tail, double size});

const Face serif = (capital: 0.66, tail: 0.22, size: 1.02);
const Face sans = (capital: 0.72, tail: 0.21, size: 1.19);

/// How wide the ink of a capital is, in shares of its size.
const Map<String, double> capitalWidths = {
  'I': 0.2, 'J': 0.4, 'M': 0.82, 'W': 0.93, 'Ж': 0.9, 'Ш': 0.95, 'І': 0.2, //
};

/// A paragraph in 10.5-point type, [spacing] points from line to line, then another one. Its
/// capital reaches from the top of the first line down to the base of the line [foot], 0 for the
/// first, or is [raised] points large and stands on the first. [apart] gives it as a line of its
/// own, as PDFium does with narrow ones.
List<String> withCapital(
  String capital,
  List<String> texts, {
  required Face face,
  double spacing = 12.6,
  int foot = 1,
  double? raised,
  bool apart = false,
}) {
  const type = 10.5;
  final ink = raised == null ? foot * spacing + type * face.capital : raised * face.capital;
  final width = ink / face.capital * capitalWidths[capital]!;
  final beside = margin + width + 4;
  PdfLine row(int index, String text, {double left = margin, double right = margin + fullWidth}) =>
      line(
        text,
        200 + index * spacing - type * face.capital,
        left: left,
        width: right - left,
        height: type * (face.capital + face.tail),
        size: type * face.size,
      );

  final first = row(0, texts.first, left: beside);
  final top = 200 + foot * spacing - ink;
  return paragraphsOf([
    pageOf([
      if (apart) ...[
        line(capital, top, width: width, height: ink, size: ink / 0.672),
        first,
      ] else
        line(
          '$capital ${texts.first}',
          top,
          height: foot == 0 ? ink + type * face.tail : ink,
          size: type * face.size,
        ),
      for (final (index, text) in texts.indexed.skip(1))
        row(index, text, left: index <= foot ? beside : margin),
      row(texts.length, 'Then another day began for all of them there', left: margin + 14),
      row(texts.length + 1, 'and nobody knew of it.', right: 160),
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

  const lines = {
    'I': [
      't rained all night, and nobody in the house',
      'slept until the morning came',
      'at last.',
    ],
    'J': [
      'ohn went down to the river, where the old',
      'ferry waited for the people',
      'of the town.',
    ],
    'M': ['artin was the first to rise, as he was on', 'every day of that long', 'winter.'],
    'W': ['hen the snow had gone, they opened all the', 'windows of the house and', 'sang.'],
    'Ж': ['изнь шла своим чередом, и никто не ждал', 'перемен до самой поздней', 'осени.'],
    'Ш': ['ёл мелкий дождь, и на улице не было ни', 'души, только ветер гнал', 'листья.'],
    'І': ['ван пришёл домой поздно, когда все уже', 'давно спали, и сел у самого', 'окна.'],
  };

  for (final (name, face) in [('a serif', serif), ('a wide sans', sans)]) {
    group('in $name face, the capital', () {
      for (final MapEntry(key: capital, value: texts) in lines.entries) {
        final whole = [
          '$capital${texts.join(' ')}',
          'Then another day began for all of them there and nobody knew of it.',
        ];

        for (final (given, apart) in [('with its line', false), ('apart', true)]) {
          for (final (percent, spacing) in [(114, 12.0), (120, 12.6), (129, 13.5)]) {
            test('$capital two lines high at $percent % spacing, given $given', () {
              expect(
                withCapital(capital, texts, face: face, spacing: spacing, apart: apart),
                whole,
              );
            });
          }

          test('$capital three lines high, given $given', () {
            final [first, second, last] = texts;
            final paragraphs = withCapital(
              capital,
              [first, second, 'and so it went on for them', last],
              face: face,
              foot: 2,
              apart: apart,
            );
            expect(paragraphs, [
              '$capital$first $second and so it went on for them $last',
              whole.last,
            ]);
          });

          for (final size in [20.0, 24.0, 30.0]) {
            test('$capital raised in $size points, given $given', () {
              expect(
                withCapital(capital, texts, face: face, foot: 0, raised: size, apart: apart),
                whole,
              );
            });
          }
        }
      }
    });
  }

  test('a paragraph that ends beside its drop capital is parted from one indented as far', () {
    final paragraphs = withCapital(
      'I',
      [
        't rained all night, and nobody in the house slept',
        'until the morning came, for the wind blew from the',
        'sea and the old roof sang with it like a great harp.',
      ],
      face: serif,
      foot: 2,
    );
    expect(paragraphs, [
      'It rained all night, and nobody in the house slept until the morning came, for the wind blew from the sea and the old roof sang with it like a great harp.',
      'Then another day began for all of them there and nobody knew of it.',
    ]);
  });

  test('a capital raised a little makes no pause after its line', () {
    // The first line has no low letters, the second no tall ones: 18 points in 10.5, a wide face.
    final paragraphs = paragraphsOf([
      pageOf([
        line('Martin rose at last when all the others had', 186.9, height: 13.1, size: 12.9),
        line('gone away, as was usual,', 206.8, width: 140, height: 8, size: 12.9),
        for (final (index, text) in [
          'Then another day began for all of them there',
          'who had waited for it all the winter through',
          'and nobody knew of it as they knew of others',
          'that came before.',
        ].indexed)
          line(text, 217.6 + index * 12.6, height: 10, size: 12.9),
      ]),
    ]);
    expect(paragraphs.first, startsWith('Martin rose at last when all the others had gone away'));
  });

  test('a word at the start of a line is none, whatever stands in the other column', () {
    final paragraphs = paragraphsOf([
      pageOf([
        for (var i = 0; i < 6; i++) ...[
          line('A ferry${'abcdef'[i]} went over the', 100 + i * pitch, width: 130),
          line('and the other column goes on', 104 + i * pitch, left: 190, width: 130),
        ],
      ]),
    ]);
    expect(paragraphs.first, startsWith('A ferrya went'));
  });
}
