import 'package:book_reader/src/pdf_book.dart';

/// A word, a compound with its hyphens or an apostrophe included.
final RegExp _word = RegExp(
  r'''[\p{L}\p{M}\p{N}]+(?:[-\u2010\u2011’'][\p{L}\p{M}\p{N}]+)*''',
  unicode: true,
);
final RegExp _firstWord = RegExp(r'^[\p{L}\p{M}\p{N}]+', unicode: true);
final RegExp _cutEnd = RegExp(r'[-\u00AD\u2010\u2011]$');
final RegExp _cutWord = RegExp(
  r'''([\p{L}\p{M}\p{N}]+(?:[-\u2010\u2011’'][\p{L}\p{M}\p{N}]+)*)[-\u2010\u2011]$''',
  unicode: true,
);
final RegExp _upperOrDigit = RegExp(r'^[\p{Lu}\p{N}]', unicode: true);
final RegExp _quote = RegExp('^[“"\'«„(]');

/// The capitals that can be a word of their own, English and Russian.
const Set<String> _oneLetterWords = <String>{'A', 'I', 'O', 'Я', 'А', 'В', 'И', 'К', 'О', 'С', 'У'};

/// Russian particles that a hyphen joins to a word: "кто-то", "где-либо".
const Set<String> _particles = <String>{'то', 'либо', 'нибудь'};

/// Russian words always written with a hyphen.
final RegExp _hyphenated = RegExp(r'^(во?-(первых|вторых|третьих)|вс[её]-таки)$');

/// "ка" follows a hyphen only after these words and endings: "ну-ка", "пойдём-ка".
final RegExp _beforeKa = RegExp(r'([йм]|те|^дай|^ну|^на)$');

/// The ends of the Russian adverbs with "по-": "по-прежнему", "по-русски".
final RegExp _adverbEnd = RegExp(r'(ому|ему|ски|ки)$');

final RegExp _capital = RegExp(r'^\p{Lu}$', unicode: true);

/// The longest word looked for at the end of a line.
const int _longestWord = 100;

/// The words the book writes inside its lines, to decide how to join what was cut apart.
final class PdfWords {
  /// Counts the words of [pages]. The first word of a line, the one after a capital that opens a
  /// line and a word cut at its end may be halves, so none of them counts.
  PdfWords(Iterable<Iterable<PdfLine>> pages) {
    for (final page in pages) {
      for (final line in page) {
        final text = line.text.trim();
        final words = _word.allMatches(text).toList();
        final to = _cutEnd.hasMatch(text) ? words.length - 1 : words.length;
        // After a capital that stands alone may come the rest of its word, not a word.
        final from = words.isNotEmpty && _capital.hasMatch(words.first[0]!) ? 2 : 1;
        for (var i = from; i < to; i++) {
          final word = words[i][0]!.toLowerCase();
          _counts[word] = (_counts[word] ?? 0) + 1;
        }
      }
    }
  }

  final Map<String, int> _counts = <String, int>{};

  /// Whether [text], a line, ends with a hyphen after a letter or a figure.
  static bool isCut(String text) => _cutAtEnd(text) != null;

  /// The word [text] ends with when a hyphen follows it. Only the end of the line is looked at:
  /// the search would take long in a line of one endless word.
  static String? _cutAtEnd(String text) => _cutWord
      .firstMatch(text.length > _longestWord ? text.substring(text.length - _longestWord) : text)
      ?.group(1);

  /// Adds the line [next] to [text], the lines of a paragraph so far: after a space, or as the
  /// rest of the word the last of them ends with. A soft hyphen always goes; a hyphen stays where
  /// it is part of the word.
  void addLine(List<String> text, String next) {
    final before = text.last;
    if (before.endsWith('\u00AD')) {
      text.last = before.substring(0, before.length - 1);
    } else if (_cutAtEnd(before) case final head?) {
      if (!_staysCut(head, next)) text.last = before.substring(0, before.length - 1);
    } else {
      text.add(' ');
    }
    text.add(next);
  }

  /// Whether the hyphen between [head] and the start of [next] belongs to the word: what the book
  /// writes elsewhere decides, then the Russian rules.
  bool _staysCut(String head, String next) {
    if (_upperOrDigit.hasMatch(next)) return true;
    final first = head.toLowerCase();
    final second = _firstWord.firstMatch(next)?[0]?.toLowerCase() ?? '';
    if (_hyphenated.hasMatch('$first-$second')) return true;
    final hyphenated = _counts['$first-$second'] ?? 0;
    final whole = _counts['$first$second'] ?? 0;
    if (hyphenated > whole) return true;
    if (whole > 0) return false;
    return _particles.contains(second) ||
        (second == 'ка' && _beforeKa.hasMatch(first)) ||
        first == 'кое' ||
        first == 'кой' ||
        (first == 'из' && (second == 'за' || second == 'под')) ||
        (first == 'по' && _adverbEnd.hasMatch(second));
  }

  /// The drop capital [capital] and the [rest] of its line: one word cut in two, unless the
  /// capital may be a word of its own ("I", "И"), the rest stands alone elsewhere in the book and
  /// the two as one do not.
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
