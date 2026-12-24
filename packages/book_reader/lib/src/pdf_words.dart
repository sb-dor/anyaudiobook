import 'package:book_reader/src/pdf_book.dart';

/// A word, a compound with its hyphens or an apostrophe included.
final RegExp _word = RegExp(
  r'[\p{L}\p{M}\p{N}]+(?:[-\u2010\u2011’' + "'" + r'][\p{L}\p{M}\p{N}]+)*',
  unicode: true,
);
final RegExp _firstWord = RegExp(r'^[\p{L}\p{M}\p{N}]+', unicode: true);
final RegExp _cutEnd = RegExp(r'[-\u00AD\u2010\u2011]$');
final RegExp _quote = RegExp(r'^[“"\x27«„(]');

/// The capitals that can be a word of their own, English and Russian.
const Set<String> _oneLetterWords = <String>{'A', 'I', 'O', 'Я', 'А', 'В', 'И', 'К', 'О', 'С', 'У'};

/// The words the book writes inside its lines, to decide how to join what was cut apart.
final class PdfWords {
  /// Counts the words of [pages]. The first word of a line and a word cut at its end may be
  /// halves, so neither counts.
  PdfWords(Iterable<Iterable<PdfLine>> pages) {
    for (final page in pages) {
      for (final line in page) {
        final text = line.text.trim();
        final words = _word.allMatches(text).toList();
        final to = _cutEnd.hasMatch(text) ? words.length - 1 : words.length;
        for (var i = 1; i < to; i++) {
          final word = words[i][0]!.toLowerCase();
          _counts[word] = (_counts[word] ?? 0) + 1;
        }
      }
    }
  }

  final Map<String, int> _counts = <String, int>{};

  /// The drop capital [capital] and the [rest] of its line: one word cut in two, unless the
  /// capital is a word of its own ("I" before "was").
  String withCapital(String capital, String rest) {
    final letter = capital.replaceFirst(_quote, '');
    final first = _firstWord.firstMatch(rest)?[0]?.toLowerCase();
    final apart =
        _oneLetterWords.contains(letter) &&
        first != null &&
        !_counts.containsKey('${letter.toLowerCase()}$first') &&
        _counts.containsKey(first);
    return apart ? '$capital $rest' : '$capital$rest';
  }
}
