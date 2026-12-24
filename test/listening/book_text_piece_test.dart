import 'package:anyaudiobook/listening/models/book_text_piece.dart';
import 'package:anyaudiobook/listening/models/listening_book.dart';
import 'package:flutter_test/flutter_test.dart';

import '../helpers/fake_listening.dart';

/// Where each piece starts and ends, and whether its paragraph ends with it.
List<(int, int, bool)> _cuts(ListeningBook book) => [
  for (final piece in BookTextPiece.of(book))
    if (piece.title == null) (piece.first, piece.end, piece.endsParagraph),
];

void main() {
  test('a paragraph is a piece', () {
    expect(
      _cuts(
        bookOf([
          ['One.', 'Two.'],
          ['Three.'],
        ]),
      ),
      [(0, 2, true), (2, 3, true)],
    );
  });

  test('a paragraph of over 40 sentences is several', () {
    expect(
      _cuts(
        bookOf([
          [for (var i = 0; i < 100; i++) 'One.'],
          ['Last.'],
        ]),
      ),
      [(0, 40, false), (40, 80, false), (80, 100, true), (100, 101, true)],
    );
  });

  test('so is one of over 3,000 letters, which would take a frame to lay out', () {
    expect(
      _cuts(
        bookOf([
          [for (var i = 0; i < 25; i++) 'a' * 300],
        ]),
      ),
      [(0, 10, false), (10, 20, false), (20, 25, true)],
    );
    // A sentence is never cut.
    expect(
      _cuts(
        bookOf([
          ['a' * 5000, 'One.'],
        ]),
      ),
      [(0, 1, false), (1, 2, true)],
    );
  });

  test('a title is a heading: the spoken one with its sentence, a made-up one without', () {
    final spoken = BookTextPiece.of(
      bookOf([
        ['The storm'],
        ['One.'],
      ], titleSpoken: true),
    );
    expect(
      [for (final piece in spoken) (piece.isHeading, piece.title)],
      [(true, null), (false, null)],
    );
    final madeUp = BookTextPiece.of(
      bookOf([
        ['One.'],
      ]),
    );
    expect(
      [for (final piece in madeUp) (piece.isHeading, piece.title, piece.first)],
      [(true, 'Part 1', 0), (false, null, 0)],
    );
  });

  test('a chapter ends its paragraph, and only a later one is set apart', () {
    final pieces = BookTextPiece.of(listeningBook(1, chapters: 2));
    expect(
      [for (final piece in pieces) (piece.first, piece.startsChapter)],
      [(0, false), (0, false), (2, false), (4, true), (4, false), (6, false)],
    );
  });
}
