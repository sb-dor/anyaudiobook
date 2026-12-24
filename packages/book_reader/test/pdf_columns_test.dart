import 'package:flutter_test/flutter_test.dart';

import 'pdf_pages.dart';

void main() {
  test('reads two columns whose lines do not start at quite the same place', () {
    final paragraphs = paragraphsOf([
      pageOf([
        for (var i = 0; i < 6; i++) ...[
          if (i < 5) line('left $i of the column', 100 + i * pitch, width: 130),
          line('right $i of the column', 100 + i * pitch, left: i == 4 ? 189.9 : 190, width: 130),
        ],
      ]),
    ]);
    final text = paragraphs.join(' ');
    expect(text.indexOf('left 4'), lessThan(text.indexOf('right 0')));
    expect(text.indexOf('right 3'), lessThan(text.indexOf('right 4')));
  });

  test('reads a page of short lines around an indented verse from the top', () {
    final lines = [
      'He sang it so:',
      'Come home, all.',
      'The end of it.',
      'Come home, the winter is over,',
      'Come home, the fields are green,',
      'The swallows are back again,',
      'Then all was still.',
      'Nobody spoke.',
      'He went out.',
    ];
    final verse = {3, 4, 5};
    final paragraphs = paragraphsOf([
      pageOf([
        for (final (index, text) in lines.indexed)
          line(
            text,
            150 + index * pitch,
            left: verse.contains(index) ? 130 : margin,
            width: verse.contains(index) ? 150 : 80,
          ),
      ]),
    ]);
    expect(paragraphs.join(' '), lines.join(' '));
  });
}
