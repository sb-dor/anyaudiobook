import 'package:flutter_test/flutter_test.dart';

import 'pdf_pages.dart';

void main() {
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
