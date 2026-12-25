/// A word for a chapter with a number after it, in digits, Roman or in words, or a number in digits
/// that stands by itself: `Chapter IV. The Pier`, `Глава первая`, `7. The Pier`.
final RegExp _numbered = RegExp(
  '^(?:'
  r'(?:chapter|глава)\s+(?:\d+|[ivxlcdm]+|(?:' // In digits and Roman.
  'one|two|three|four|five|six|seven|eight|nine|ten|eleven|twelve|'
  '(?:thir|four|fif|six|seven|eigh|nine)teen|'
  r'(?:twen|thir|for|fif|six|seven|eigh|nine)ty(?:[-\s](?:one|two|three|four|five|six|seven|eight|nine))?|'
  'первая|вторая|третья|четв[её]ртая|пятая|шестая|седьмая|восьмая|девятая|десятая|'
  '(?:один|две|три|четыр|пят|шест|сем|восем|девят)надцатая|'
  'двадцатая|тридцатая|сороковая|пятидесятая|'
  r'(?:двадцать|тридцать|сорок|пятьдесят)\s+'
  '(?:первая|вторая|третья|четв[её]ртая|пятая|шестая|седьмая|восьмая|девятая)'
  '))'
  r'|\d+'
  r')(?![\p{L}\p{N}])',
  caseSensitive: false,
  unicode: true,
);

/// Whether the [title] of a chapter begins with a number of its own. The app counts title pages and
/// prefaces too, so its number is often another.
bool hasOwnNumber(String title) => _numbered.hasMatch(title.trim());
