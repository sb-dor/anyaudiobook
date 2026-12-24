import 'package:characters/characters.dart';

/// What ends a sentence: the Latin, CJK, Arabic and Hindi marks.
const String _stops = '.!?…‼⁇⁈⁉‽。！？．｡؟۔।॥';

/// The CJK stops, after which the next sentence follows without a space.
const String _cjkStops = '。！？．｡';

/// Quotes and brackets that stay with the stop before them.
const String _closers = ')]}"\'”’»›」』）】》〉*';

/// Quotes that open in English and close in German and French: they stay with a stop only when
/// nothing is written onto them.
const String _openersOrClosers = '“‘«‹';

/// What may stand between a stop and the first letter of the next sentence.
const String _beforeFirstLetter = ' —–―-"\'«»‹›„“”‚‘’([{¿¡<「『（【《〈';

/// The dashes that may follow a stop with no space between. A hyphen written onto a stop joins a
/// compound: "U.S.-Soviet", "Ж.-Ж. Руссо".
const String _dashes = '—–―';

/// Abbreviations that another word always follows, so their period ends nothing. Lower case.
const Set<String> _neverLast = <String>{
  'mr', 'mrs', 'ms', 'mx', 'dr', 'prof', 'rev', 'fr', 'st', 'mt', 'sgt', 'capt', 'lt', 'col', //
  'gen',
  'maj',
  'gov',
  'sen',
  'hon',
  'messrs',
  'mme',
  'mlle',
  'jr',
  'sr',
  'vs',
  'v',
  'cf',
  'viz',
  'e.g',
  'i.e',
  'ул', 'св', 'проф', 'ср', 'напр', 'наб', 'пл', 'пер', 'просп', 'тов', 'акад', 'доц',
  'ген', 'кн', 'англ', 'лат', 'фр', 'т.е', 'т.к', 'т.н', 'т.о',
};

/// Abbreviations that go on only when a number follows: "No. 5", but "No. I won't."
const Set<String> _beforeNumbers = <String>{
  'no', 'nos', 'p', 'pp', 'vol', 'ch', 'art', 'fig', 'approx', 'jan', 'feb', 'mar', 'apr', 'jun', //
  'jul', 'aug', 'sep', 'sept', 'oct', 'nov', 'dec',
  'стр', 'с', 'п', 'гл', 'д', 'кв', 'рис', 'табл', 'ок',
};

/// Russian words for a town or a river, which a name follows ("г. Москва") unless they close a
/// number ("в 1887 г.", "100 р.") that no other number follows ("5 р. 50 коп.").
const Set<String> _beforePlaceNames = <String>{'г', 'пос', 'дер', 'р'};

/// The second words of "т. е.", "т. к.", "т. н." and "т. о.".
const Set<String> _afterT = <String>{'е', 'к', 'н', 'о'};

/// "Junior" and "senior" after a surname; after a number "мл." is millilitres.
const Set<String> _afterNames = <String>{'мл', 'ст'};

/// Russian numbers written out, which make "см." centimetres and not "see".
final RegExp _numberWord = RegExp(
  '^(одн(а|о|ой|ого)|один|две?|двух|три|тр[её]х|четыр(е|[её]х)|пят[ьи]|шест[ьи]|семи?|восемь|'
  'восьми|девят[ьи]|десят[ьи]|[а-яё]+(надцат[ьи]|дцат[ьи]|десят[и]?)|сорока?|девяност[оа]|ст[оа]|'
  r'двести|триста|четыреста|[а-яё]+сот|полтор[аы]|несколько|пару)$',
  caseSensitive: false,
  unicode: true,
);

final RegExp _invisible = RegExp('[\u00AD\u200B\uFEFF]');
final RegExp _spaces = RegExp('[\\s\u0085]+');
final RegExp _letterOrDigit = RegExp(r'[\p{L}\p{N}]', unicode: true);
final RegExp _cjkLetter = RegExp(
  r'[\p{Script=Han}\p{Script=Hiragana}\p{Script=Katakana}]',
  unicode: true,
);

/// A part of a word: a mark is one too, or the stress in "сне́г." would leave "г.".
final RegExp _wordPart = RegExp(r'[\p{L}\p{N}\p{M}]', unicode: true);
final RegExp _digits = RegExp(r'^\p{Nd}+$', unicode: true);
final RegExp _romanNumber = RegExp(r'^[IVXL]+$');
final RegExp _footnote = RegExp(r'\[\d{1,3}\]');

/// Cuts [paragraph] into the sentences to be spoken, none longer than [limit] UTF-16 code units
/// (300 is the engine's own limit).
///
/// The sentences are trimmed, with every run of white space made one plain space and soft hyphens
/// dropped. No letter or digit is lost. Punctuation is never a sentence of its own: it stays with a
/// neighbour, or is left out when it has none.
///
/// A sentence ends at a stop with its closing quotes and brackets, unless the next word starts in
/// lower case, or the stop belongs to an abbreviation, an initial or the number of a list. Where
/// that is in doubt the text is not cut: a cut in the wrong place is heard. A longer sentence is
/// cut after its last comma, semicolon, colon or dash before [limit], otherwise at a space,
/// otherwise between two characters.
List<String> splitSentences(String paragraph, {int limit = 300}) {
  final text = paragraph.replaceAll(_invisible, '').replaceAll(_spaces, ' ').trim();
  final sentences = _withoutLonePunctuation(text, _sentenceRanges(text));
  final pieces = <(int, int)>[
    for (final (start, end) in sentences) ..._cut(text, start, end, limit),
  ];
  return <String>[
    for (final (start, end) in _withoutLonePunctuation(text, pieces, limit: limit))
      text.substring(start, end),
  ];
}

/// The start of a long [sentence], to be spoken while the rest is still being made, and that rest.
/// Joined with a space they give [sentence] back.
///
/// A sentence of up to 80 code units stays whole (the rest is `null`). A longer one is cut after
/// the first comma, semicolon, colon or dash that makes a beginning of 30 to 80, otherwise at the
/// last space before 80; without a space there it stays whole.
(String, String?) shortBeginning(String sentence) {
  if (sentence.length <= 80) return (sentence, null);
  int? cut;
  for (var i = 1; i <= 80; i++) {
    if (sentence[i] != ' ') continue;
    cut = i;
    if (i >= 30 && _endsClause(sentence, i - 1)) break;
  }
  if (cut == null) return (sentence, null);
  final beginning = sentence.substring(0, cut);
  final rest = sentence.substring(cut + 1);
  if (!_letterOrDigit.hasMatch(beginning) || !_letterOrDigit.hasMatch(rest)) {
    return (sentence, null);
  }
  return (beginning, rest);
}

/// Where the sentences of [text] start and end, in order.
List<(int, int)> _sentenceRanges(String text) {
  final ranges = <(int, int)>[];
  var start = 0;
  var i = 0;
  while (i < text.length) {
    if (!_stops.contains(text[i])) {
      i++;
      continue;
    }
    final stopsEnd = _stopsEnd(text, i);
    final end = _closersEnd(text, i, stopsEnd);
    if (_endsSentence(text, start: start, stop: i, stopsEnd: stopsEnd, end: end)) {
      ranges.add((start, end));
      start = end < text.length && text[end] == ' ' ? end + 1 : end;
    }
    i = end;
  }
  if (start < text.length) ranges.add((start, text.length));
  return ranges;
}

/// The end of the run of stops at [i]: "?!", "!..", and the spaced ". . .".
int _stopsEnd(String text, int i) {
  var end = i + 1;
  while (end < text.length) {
    if (_stops.contains(text[end])) {
      end++;
    } else if (text[i] == '.' && _isSpacedDot(text, end)) {
      end += 2;
    } else {
      break;
    }
  }
  return end;
}

bool _isSpacedDot(String text, int i) =>
    text[i] == ' ' &&
    i + 1 < text.length &&
    text[i + 1] == '.' &&
    (i + 2 == text.length || text[i + 2] == ' ' || text[i + 2] == '.');

/// The end of the quotes, brackets and footnote marks after the stops that run from [stop] to [i].
int _closersEnd(String text, int stop, int i) {
  var end = i;
  while (end < text.length) {
    final char = text[end];
    if (_closers.contains(char)) {
      end++;
    } else if (_openersOrClosers.contains(char) &&
        !_cjkStops.contains(text[stop]) &&
        _nothingWrittenAfter(text, end)) {
      end++;
    } else if (char == ' ' &&
        end + 1 < text.length &&
        '»›'.contains(text[end + 1]) &&
        _nothingWrittenAfter(text, end + 1)) {
      end += 2; // French puts a space before the closing quote.
    } else if (_footnote.matchAsPrefix(text, end) case final Match footnote) {
      end = footnote.end;
    } else {
      break;
    }
  }
  return end;
}

bool _nothingWrittenAfter(String text, int i) =>
    i + 1 == text.length || !_letterOrDigit.hasMatch(text[i + 1]);

/// Whether the sentence that began at [start] ends at [end], after the stops from [stop] to
/// [stopsEnd] and what closes them.
bool _endsSentence(
  String text, {
  required int start,
  required int stop,
  required int stopsEnd,
  required int end,
}) {
  if (end == text.length) return true;
  final spaced = text[end] == ' ';
  if (!spaced && !_dashes.contains(text[end])) {
    var cjk = stop > 0 && _cjkLetter.hasMatch(text[stop - 1]);
    for (var i = stop; i < stopsEnd; i++) {
      cjk = cjk || _cjkStops.contains(text[i]);
    }
    if (!cjk) return false;
  }
  var next = end;
  while (next < text.length && _beforeFirstLetter.contains(text[next])) {
    next++;
  }
  if (next < text.length && (_isLowerCase(text[next]) || ',;:'.contains(text[next]))) return false;
  final loneDot = stopsEnd == stop + 1 && end == stopsEnd && text[stop] == '.';
  return !loneDot || !spaced || !_isAbbreviation(text, start: start, dot: stop);
}

/// Whether the period at [dot], with a space after it, belongs to the word before it.
bool _isAbbreviation(String text, {required int start, required int dot}) {
  final wordStart = _wordStart(text, dot);
  final word = text.substring(wordStart, dot);
  if (word.isEmpty) return false;
  final lower = word.toLowerCase();
  if (_neverLast.contains(lower)) return true;

  final next = text[dot + 2];
  final numberNext = _digits.hasMatch(next);
  if (numberNext && (_beforeNumbers.contains(lower) || _beforePlaceNames.contains(lower))) {
    return true;
  }

  // The word before this one, when a single space parts them.
  final previous = wordStart > 1 && text[wordStart - 1] == ' '
      ? text.substring(_wordStart(text, wordStart - 1), wordStart - 1)
      : '';
  if (previous.toLowerCase() == 'т.' && _afterT.contains(lower)) return true;
  if (_afterNames.contains(lower)) return previous.isNotEmpty && _isUpperCase(previous[0]);
  if (lower == 'см') return !_isNumber(previous);
  if (_beforePlaceNames.contains(lower)) {
    return !(previous.isNotEmpty && _digits.hasMatch(previous[previous.length - 1])) &&
        !_romanNumber.hasMatch(previous);
  }

  // Initials: "J.", "J.H.", "А. С.". A dash or a quote after them starts a new sentence instead.
  if (word.split('.').every((part) => part.length == 1 && _isUpperCase(part))) {
    // "So do I." and "от А до Я." end a sentence: an initial seldom follows a small word so.
    final pronoun =
        (word == 'I' || word == 'Я') && previous.isNotEmpty && _isLowerCase(previous[0]);
    return !pronoun && _letterOrDigit.hasMatch(next);
  }

  // "1. Apples": the number of a list item, at the start or after a colon.
  return word.length <= 3 &&
      _digits.hasMatch(word) &&
      (wordStart == start || (wordStart > 1 && ':;'.contains(text[wordStart - 2])));
}

bool _isNumber(String word) =>
    word.isNotEmpty && (_digits.hasMatch(word[word.length - 1]) || _numberWord.hasMatch(word));

/// The start of the word, dots inside included, that ends before [end]. No abbreviation is long, so
/// it looks no further back than a few characters.
int _wordStart(String text, int end) {
  var start = end;
  while (start > 0 &&
      end - start < 24 &&
      (text[start - 1] == '.' || _wordPart.hasMatch(text[start - 1]))) {
    start--;
  }
  while (start < end && text[start] == '.') {
    start++;
  }
  return start;
}

bool _isLowerCase(String char) => char.toUpperCase() != char && char.toLowerCase() == char;

bool _isUpperCase(String char) => char.toLowerCase() != char && char.toUpperCase() == char;

/// Whether the character at [i] is punctuation a long sentence may be cut after.
bool _endsClause(String text, int i) {
  final char = text[i];
  if ('，、；：—―'.contains(char)) return true;
  final spaceAfter = i + 1 < text.length && text[i + 1] == ' ';
  if (',;:،؛'.contains(char)) return spaceAfter;
  return (char == '–' || char == '-') && spaceAfter && i > 0 && text[i - 1] == ' ';
}

/// [start] to [end] of [text] in pieces of at most [limit] code units, in one pass.
List<(int, int)> _cut(String text, int start, int end, int limit) {
  if (end - start <= limit) return <(int, int)>[(start, end)];
  final pieces = <(int, int)>[];
  var from = start; // the start of the piece being filled
  var offset = start; // the end of what it holds
  int? clause; // the end of its last clause
  int? space; // its last space

  void cutAt(int to) {
    pieces.add((from, to));
    from = to < end && text[to] == ' ' ? to + 1 : to;
    clause = null;
    if (space case final int last when last < from) space = null;
  }

  for (final character in text.substring(start, end).characters) {
    final next = offset + character.length;
    if (character == ' ') space = offset;
    while (next - from > limit && offset > from) {
      cutAt(clause ?? space ?? offset);
    }
    if (from <= offset) {
      // One character longer than the limit, a long joined emoji say: cut between code points.
      if (next - from > limit) {
        var at = offset;
        for (final rune in character.runes) {
          final width = rune > 0xFFFF ? 2 : 1;
          if (at + width - from > limit && at > from) cutAt(at);
          at += width;
        }
      }
      if (_endsClause(text, next - 1)) clause = next;
    }
    offset = next;
  }
  if (from < end) pieces.add((from, end));
  return pieces;
}

/// [ranges] with each that has no letter and no digit joined to the one before it (at the start,
/// to the one after it), or left out when that would pass [limit].
List<(int, int)> _withoutLonePunctuation(String text, List<(int, int)> ranges, {int? limit}) {
  bool fits(int start, int end) => limit == null || end - start <= limit;
  final result = <(int, int)>[];
  int? leading;
  for (final (start, end) in ranges) {
    if (_letterOrDigit.hasMatch(text.substring(start, end))) {
      final from = leading;
      result.add((from != null && fits(from, end) ? from : start, end));
      leading = null;
    } else if (result.isEmpty) {
      leading ??= start;
    } else if (fits(result.last.$1, end)) {
      result.last = (result.last.$1, end);
    }
  }
  return result;
}
