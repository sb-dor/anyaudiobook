/// The languages the voices speak (Supertonic 3 in sherpa-onnx), without `na`.
const Set<String> speechLanguages = <String>{
  'ar', 'bg', 'cs', 'da', 'de', 'el', 'en', 'es', 'et', 'fi', 'fr', 'hi', 'hr', 'hu', 'id', //
  'it', 'ja', 'ko', 'lt', 'lv', 'nl', 'pl', 'pt', 'ro', 'ru', 'sk', 'sl', 'sv', 'tr', 'uk', 'vi',
};

/// The three-letter codes (ISO 639-2, both forms) of [speechLanguages].
const Map<String, String> _threeLetterCodes = <String, String>{
  'ara': 'ar', 'bul': 'bg', 'ces': 'cs', 'cze': 'cs', 'dan': 'da', 'deu': 'de', 'ger': 'de', //
  'ell': 'el', 'gre': 'el', 'eng': 'en', 'spa': 'es', 'est': 'et', 'fin': 'fi', 'fra': 'fr',
  'fre': 'fr', 'hin': 'hi', 'hrv': 'hr', 'hun': 'hu', 'ind': 'id', 'ita': 'it', 'jpn': 'ja',
  'kor': 'ko', 'lit': 'lt', 'lav': 'lv', 'nld': 'nl', 'dut': 'nl', 'pol': 'pl', 'por': 'pt',
  'ron': 'ro', 'rum': 'ro', 'rus': 'ru', 'slk': 'sk', 'slo': 'sk', 'slv': 'sl', 'swe': 'sv',
  'tur': 'tr', 'ukr': 'uk', 'vie': 'vi',
};

final RegExp _letter = RegExp(r'\p{L}', unicode: true);
final RegExp _cyrillic = RegExp(r'(?=\p{L})\p{Script=Cyrillic}', unicode: true);
final RegExp _ukrainian = RegExp('[іїєґІЇЄҐ]');
final RegExp _regionSeparator = RegExp('[-_]');

/// The language of a book: one of [speechLanguages], or `na` for the voice to work it out itself.
///
/// [declared] is what the file says, in any case, with or without a region ('en-GB'), two or
/// three letters long; it wins when the voices speak it. Otherwise [sample], a part of the book's
/// text, decides: mostly Cyrillic is Ukrainian or Russian, anything else is `na`.
String detectLanguage(String sample, {String? declared}) {
  if (declared != null) {
    final code = declared.trim().toLowerCase().split(_regionSeparator).first;
    final language = _threeLetterCodes[code] ?? code;
    if (speechLanguages.contains(language)) return language;
  }
  final cyrillic = _cyrillic.allMatches(sample).length;
  if (cyrillic * 2 <= _letter.allMatches(sample).length) return 'na';
  // One Ukrainian name in a Russian book must not turn it Ukrainian: in Ukrainian text these
  // letters are several in every hundred.
  return _ukrainian.allMatches(sample).length * 100 >= cyrillic ? 'uk' : 'ru';
}
