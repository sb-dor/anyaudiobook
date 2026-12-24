import 'package:book_reader/src/raw_book.dart';
import 'package:flutter_test/flutter_test.dart';

import 'book_files.dart';

/// A title, the headings the text of its chapter starts with, and what is spoken before the text.
const List<(String, List<String>, List<String>)> _cases = <(String, List<String>, List<String>)>[
  // Headings that say the title, whole or piece by piece, are said by it.
  ('Chapter 1', ['Chapter 1'], ['Chapter 1']),
  ('Chapter 1: The Start', ['Chapter 1', 'The Start'], ['Chapter 1: The Start']),
  ('Chapter 1: The Start', ['The Start'], ['Chapter 1: The Start']),
  ('Chapter 1: The Start', ['Chapter 1'], ['Chapter 1: The Start']),
  ('Chapter 1: The Start', ['the start.', 'CHAPTER 1'], ['Chapter 1: The Start']),
  // Headings that say more than the title are the fuller title.
  ('Chapter 1', ['Chapter 1: The Start'], ['Chapter 1: The Start']),
  ('The Start', ['Chapter 1', 'The Start'], ['Chapter 1. The Start']),
  // A heading is used up with the title: what comes after is its own.
  ('War and Peace', ['War and Peace', 'War'], ['War and Peace', 'War']),
  ('War and Peace', ['War', 'Peace'], ['War and Peace']),
  ('War and Peace', ['War and', 'Peace', 'Peace'], ['War and Peace', 'Peace']),
  ('Morning', ['Morning', 'MORNING'], ['Morning', 'MORNING']),
  // A part of a word, or of the middle of the title, is no repeat.
  ('Part 10', ['Part 1'], ['Part 10', 'Part 1']),
  ('The Old Man', ['Old'], ['The Old Man', 'Old']),
];

void main() {
  group('a title and the headings under it', () {
    for (final (title, headings, spoken) in _cases) {
      test('$title over ${headings.join(' | ')}', () {
        final chapter = RawChapter(
          title: title,
          paragraphs: <String>[...headings, 'Text.'],
          headings: headings.length,
        );
        final book = bookText(RawBook(chapters: <RawChapter>[chapter]), fileName: 'a');
        expect(sentencesOf(book.chapters.single), [...spoken, 'Text.']);
      });
    }

    test('keeps a first paragraph that says what the title says', () {
      const chapter = RawChapter(title: 'Yes', paragraphs: <String>['Yes', 'Text.']);
      final book = bookText(const RawBook(chapters: <RawChapter>[chapter]), fileName: 'a');
      expect(sentencesOf(book.chapters.single), ['Yes', 'Yes', 'Text.']);
    });
  });
}
