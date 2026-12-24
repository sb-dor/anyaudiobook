import 'package:book_reader/src/block_text.dart';
import 'package:book_reader/src/book_problem.dart';
import 'package:book_reader/src/book_text.dart';
import 'package:book_reader/src/language.dart';
import 'package:book_reader/src/sentences.dart';
import 'package:characters/characters.dart';

/// The most sentences a book without chapters keeps in one piece.
const int _partSentences = 2000;

/// The longest title; a longer heading is text, not the title of a chapter.
const int _titleLength = 200;

/// The most heading lines that together make a chapter's title.
const int _titleLines = 8;

/// How much of the text decides the language.
const int _sampleLength = 10000;

final RegExp _word = RegExp(r'[\p{L}\p{N}]+', unicode: true);

/// A chapter as a format found it.
final class RawChapter {
  const RawChapter({required this.paragraphs, this.title, this.headings = 0});

  /// The title the file gives it.
  final String? title;

  /// The text, white space as written.
  final List<String> paragraphs;

  /// How many of the first [paragraphs] are headings of the chapter. Only these are compared with
  /// the [title], which may say the same.
  final int headings;
}

/// A book as a format found it, before the rules that all formats share.
final class RawBook {
  const RawBook({required this.chapters, this.title, this.author, this.language});

  final String? title;
  final String? author;
  final String? language;
  final List<RawChapter> chapters;
}

/// What [raw], from the file [fileName], is read aloud as: the same for every format.
///
/// Throws [BookProblemException] with [BookProblem.noText] when nothing is left to read.
BookText bookText(RawBook raw, {required String fileName}) {
  final sample = StringBuffer();
  final chapters = <(String?, List<List<String>>)>[];
  final everything = <List<String>>[];
  for (final chapter in raw.chapters) {
    final paragraphs = <List<String>>[];
    var headings = 0;
    for (final (index, paragraph) in chapter.paragraphs.indexed) {
      final sentences = splitSentences(paragraph);
      if (sentences.isEmpty) continue;
      paragraphs.add(sentences);
      if (index < chapter.headings) headings++;
      if (sample.length < _sampleLength) sample.writeAll(sentences, ' ');
    }
    if (paragraphs.isEmpty) continue;
    everything.addAll(paragraphs);

    var title = _clean(chapter.title);
    if (title != null && title.length > _titleLength) title = null;
    if (title != null) {
      final (fuller, said) = _withHeadings(title, <String>[
        for (final paragraph in paragraphs.take(headings)) paragraph.join(' '),
      ]);
      title = fuller;
      paragraphs.removeRange(0, said);
    }
    chapters.add((title, paragraphs));
  }
  if (chapters.isEmpty) throw const BookProblemException(BookProblem.noText);
  // A book of nothing but headings has its text in them.
  if (chapters.every((chapter) => chapter.$2.isEmpty)) {
    chapters
      ..clear()
      ..add((null, everything));
  }

  final title = _short(_clean(raw.title)) ?? _nameOf(fileName);
  final language = detectLanguage(sample.toString(), declared: raw.language);
  final part = language == 'ru' ? 'Часть' : 'Part';
  // A made-up name counts the chapters that need one; the first of the book takes the book's.
  var unnamed = 0;
  final result = <ChapterText>[];
  for (final (index, (chapterTitle, paragraphs)) in chapters.indexed) {
    if (chapterTitle == null) unnamed++;
    result.add(
      ChapterText(
        title: chapterTitle ?? (index == 0 ? title : '$part $unnamed'),
        titleSpoken: chapterTitle != null,
        paragraphs: <List<String>>[
          if (chapterTitle != null) <String>[chapterTitle],
          ...paragraphs,
        ],
      ),
    );
  }
  // With text in one chapter only, the others are titles, and the book is as one without them.
  final oneText = chapters.where((chapter) => chapter.$2.isNotEmpty).length == 1;
  return BookText(
    title: title,
    author: _short(_clean(raw.author)),
    language: language,
    chapters: oneText ? _cut(result, part) : result,
  );
}

/// [text] as the sentences are cleaned, in one line; `null` when nothing is left.
String? _clean(String? text) {
  if (text == null) return null;
  final line = splitSentences(text).join(' ');
  return line.isEmpty ? null : line;
}

/// [text], the name of a book or its author, cut where it is too long to be one.
String? _short(String? text) => text == null || text.length <= _titleLength
    ? text
    : text.characters.take(_titleLength).toString();

/// The words of [text] in lower case, a space around each; empty when there are none.
String _words(String text) {
  final words = _word.allMatches(text.toLowerCase()).map((match) => match[0]).join(' ');
  return words.isEmpty ? '' : ' $words ';
}

/// The title of a chapter that the book calls [title] and whose text starts with [headings], and
/// how many of these it says, so that they are not read again. The cases are tabled in
/// `test/raw_book_test.dart`.
///
/// Headings that, joined in their order, hold the whole title are it, or the fuller title
/// ("Chapter 1", "The Start" for "The Start"). Else they use the title up piece by piece: a
/// heading repeats it when it is the start or the end of what is left of it, in whole words. Once
/// the title is used up, what follows is text.
(String, int) _withHeadings(String title, List<String> headings) {
  final wanted = _words(title);
  if (wanted.isEmpty) return (title, 0);
  for (var count = 1; count <= headings.length && count <= _titleLines; count++) {
    final joined = joinTitle(headings.take(count));
    final words = _words(joined);
    if (!words.contains(wanted)) continue;
    if (joined.length > _titleLength) break;
    return (words == wanted ? title : joined, count);
  }
  var left = wanted;
  var said = 0;
  while (said < headings.length) {
    final words = _words(headings[said]);
    // Both have a space around each word, so only whole words match.
    if (words.isNotEmpty && left.startsWith(words)) {
      left = left.substring(words.length - 1);
    } else if (words.isNotEmpty && left.endsWith(words)) {
      left = left.substring(0, left.length - words.length + 1);
    } else {
      break;
    }
    said++;
  }
  return (title, said);
}

String _nameOf(String fileName) {
  var name = fileName.substring(fileName.lastIndexOf(RegExp(r'[/\\]')) + 1);
  if (name.toLowerCase().endsWith('.zip')) name = name.substring(0, name.length - 4);
  final dot = name.lastIndexOf('.');
  if (dot > 0) name = name.substring(0, dot);
  name = name.trim();
  return name.isEmpty ? fileName : name;
}

/// [chapters], of which one holds the text, cut into parts at paragraph ends when they are long.
List<ChapterText> _cut(List<ChapterText> chapters, String part) {
  final paragraphs = <List<String>>[for (final chapter in chapters) ...chapter.paragraphs];
  final total = paragraphs.fold(0, (sum, paragraph) => sum + paragraph.length);
  if (total <= _partSentences) return chapters;

  final pieces = <List<List<String>>>[<List<String>>[]];
  var count = 0;
  for (final paragraph in paragraphs) {
    if (count > 0 && count + paragraph.length > _partSentences) {
      pieces.add(<List<String>>[]);
      count = 0;
    }
    pieces.last.add(paragraph);
    count += paragraph.length;
  }
  return <ChapterText>[
    for (final (index, paragraphs) in pieces.indexed)
      ChapterText(title: '$part ${index + 1}', titleSpoken: false, paragraphs: paragraphs),
  ];
}
