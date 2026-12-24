import 'package:anyaudiobook/listening/models/listening_book.dart';
import 'package:flutter_test/flutter_test.dart';

/// Twelve sentences of ten letters. Paragraphs start at 0, 5, 7 and 9, chapters at 0 and 7.
ListeningBook _book() => ListeningBook(
  id: 1,
  title: 'Emma',
  language: 'en',
  voice: 3,
  usesDefaultVoice: false,
  place: 0,
  chapters: const <BookChapter>[
    BookChapter(title: 'One', titleSpoken: false, firstSentence: 0, sentenceCount: 7),
    BookChapter(title: 'Two', titleSpoken: false, firstSentence: 7, sentenceCount: 5),
  ],
  sentences: <BookSentence>[
    for (var i = 0; i < 12; i++)
      BookSentence(
        text: '0123456789',
        paragraph: switch (i) {
          < 5 => 0,
          < 7 => 1,
          < 9 => 2,
          _ => 3,
        },
      ),
  ],
);

void main() {
  final book = _book();

  test('the previous paragraph is the start of this one, or the one before from its start', () {
    expect(book.previousParagraph(6), 5);
    expect(book.previousParagraph(5), 0);
    expect(book.previousParagraph(0), 0);
    expect(book.previousParagraph(3), 0);
    // Across the start of a chapter.
    expect(book.previousParagraph(7), 5);
  });

  test('the next paragraph is its first sentence; from the last one it stays', () {
    expect(book.nextParagraph(5), 7);
    expect(book.nextParagraph(0), 5);
    expect(book.nextParagraph(3), 5);
    expect(book.nextParagraph(9), 9);
    expect(book.nextParagraph(11), 11);
  });

  test('knows the chapter of a sentence, and its last sentence', () {
    expect([0, 6, 7, 11].map(book.chapterOf), [0, 0, 1, 1]);
    expect([5, 6, 7, 11].map(book.endsChapter), [false, true, false, true]);
  });

  test('a chapter without sentences has none of them', () {
    final gaps = ListeningBook(
      id: 1,
      title: 'Emma',
      language: 'en',
      voice: 0,
      usesDefaultVoice: true,
      place: 0,
      chapters: const <BookChapter>[
        BookChapter(title: 'Empty', titleSpoken: false, firstSentence: 0, sentenceCount: 0),
        BookChapter(title: 'One', titleSpoken: false, firstSentence: 0, sentenceCount: 1),
        BookChapter(title: 'Empty too', titleSpoken: false, firstSentence: 1, sentenceCount: 0),
      ],
      sentences: const <BookSentence>[BookSentence(text: 'Hi.', paragraph: 0)],
    );
    expect(gaps.chapterOf(0), 1);
    expect(gaps.endsChapter(0), isTrue);
  });

  test('the time of a chapter comes from its letters', () {
    final time = book.chapterTime(9, speed: 1, lettersPerSecond: 10);
    expect(time.heard, const Duration(seconds: 2));
    expect(time.left, const Duration(seconds: 3));
    expect(book.chapterTime(7, speed: 1, lettersPerSecond: 10), (
      heard: Duration.zero,
      left: const Duration(seconds: 5),
    ));
  });

  test('at speed 2 half as much is left', () {
    final slow = book.chapterTime(8, speed: 1, lettersPerSecond: 13);
    final fast = book.chapterTime(8, speed: 2, lettersPerSecond: 13);
    expect(fast.left.inMicroseconds * 2, closeTo(slow.left.inMicroseconds, 2));
  });

  test('changed details keep the text', () {
    final changed = book.withDetails(
      title: 'Persuasion',
      language: 'fr',
      voice: 7,
      usesDefaultVoice: true,
    );
    expect(
      (changed.title, changed.language, changed.voice, changed.usesDefaultVoice),
      ('Persuasion', 'fr', 7, true),
    );
    expect(changed.sentences, same(book.sentences));
    expect(changed.chapters, same(book.chapters));
    expect(changed.id, book.id);
  });
}
