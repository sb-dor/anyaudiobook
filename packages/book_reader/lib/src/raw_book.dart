import 'package:book_reader/src/book_problem.dart';
import 'package:book_reader/src/book_text.dart';
import 'package:book_reader/src/language.dart';
import 'package:book_reader/src/sentences.dart';
import 'package:characters/characters.dart';

/// The most sentences a book without chapters keeps in one piece.
const int _partSentences = 2000;

/// The longest title, in characters; a longer one is no title but a fault of the file.
const int _titleLength = 200;

/// How much of the text decides the language.
const int _sampleLength = 10000;

final RegExp _notLetterOrDigit = RegExp(r'[^\p{L}\p{N}]', unicode: true);

/// A chapter as a format found it.
final class RawChapter {
  const RawChapter({required this.paragraphs, this.title});

  /// The title the file gives it.
  final String? title;

  /// The text, white space as written. The title may or may not be among the first of them.
  final List<String> paragraphs;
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
  var hasText = false;
  for (final chapter in raw.chapters) {
    if (chapter.paragraphs.isEmpty) continue;
    final paragraphs = <List<String>>[];
    for (final paragraph in chapter.paragraphs) {
      final sentences = splitSentences(paragraph);
      if (sentences.isEmpty) continue;
      paragraphs.add(sentences);
      if (sample.length < _sampleLength) sample.writeAll(sentences, ' ');
    }
    if (paragraphs.isEmpty) continue;
    final title = _clean(chapter.title);
    if (title != null) _dropRepeated(paragraphs, title);
    hasText = hasText || paragraphs.isNotEmpty;
    chapters.add((title, paragraphs));
  }
  if (!hasText) throw const BookProblemException(BookProblem.noText);

  final title = _clean(raw.title) ?? _nameOf(fileName);
  final author = _clean(raw.author);
  final language = detectLanguage(sample.toString(), declared: raw.language);
  final part = language == 'ru' ? 'Часть' : 'Part';
  final result = <ChapterText>[
    for (final (index, (chapterTitle, paragraphs)) in chapters.indexed)
      ChapterText(
        title: chapterTitle ?? (index == 0 ? title : '$part ${index + 1}'),
        titleSpoken: chapterTitle != null,
        paragraphs: <List<String>>[
          if (chapterTitle != null) <String>[chapterTitle],
          ...paragraphs,
        ],
      ),
  ];
  return BookText(
    title: title,
    author: author,
    language: language,
    chapters: result.length == 1 ? _parts(result.single, part) : result,
  );
}

/// [text] as the sentences are cleaned, in one line; `null` when nothing is left.
String? _clean(String? text) {
  if (text == null) return null;
  final line = splitSentences(text).join(' ');
  if (line.isEmpty) return null;
  return line.length <= _titleLength ? line : line.characters.take(_titleLength).toString();
}

String _nameOf(String fileName) {
  var name = fileName.substring(fileName.lastIndexOf(RegExp(r'[/\\]')) + 1);
  if (name.toLowerCase().endsWith('.zip')) name = name.substring(0, name.length - 4);
  final dot = name.lastIndexOf('.');
  if (dot > 0) name = name.substring(0, dot);
  name = name.trim();
  return name.isEmpty ? fileName : name;
}

/// Takes the title off the start of [paragraphs], where the text itself starts with it: in one
/// paragraph or over a few ("Chapter 1", "The Start"), and once more if a line repeats it.
void _dropRepeated(List<List<String>> paragraphs, String title) {
  String key(String text) => text.replaceAll(_notLetterOrDigit, '').toLowerCase();
  final wanted = key(title);
  if (wanted.isEmpty) return;
  for (var round = 0; round < 2; round++) {
    final found = StringBuffer();
    for (var i = 0; i < paragraphs.length && i < 5; i++) {
      found.write(key(paragraphs[i].join(' ')));
      final start = found.toString();
      if (start == wanted) {
        paragraphs.removeRange(0, i + 1);
        break;
      }
      if (!wanted.startsWith(start)) return;
    }
  }
}

/// [chapter], the only one, cut into parts at paragraph ends when it is long.
List<ChapterText> _parts(ChapterText chapter, String part) {
  final total = chapter.paragraphs.fold(0, (sum, paragraph) => sum + paragraph.length);
  if (total <= _partSentences) return <ChapterText>[chapter];

  final pieces = <List<List<String>>>[<List<String>>[]];
  var count = 0;
  for (final paragraph in chapter.paragraphs) {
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
