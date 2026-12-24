import 'package:anyaudiobook/listening/models/listening_book.dart';
import 'package:meta/meta.dart';

/// A paragraph of more sentences or letters than this is laid out in several pieces: one of 12,000
/// letters took a whole frame.
const int _maxSentences = 40;
const int _maxLetters = 3000;

/// A piece of the text that is laid out by itself: the sentences from [first] to before [end], a
/// paragraph as a rule; or a [title] that is not spoken.
@immutable
final class BookTextPiece {
  const BookTextPiece._({
    required this.first,
    required this.sentences,
    required this.joint,
    this.title,
    this.isHeading = false,
    this.startsChapter = false,
    this.endsParagraph = true,
  });

  /// The pieces of the whole [book].
  static List<BookTextPiece> of(ListeningBook book) {
    // Japanese is written without spaces, also between sentences.
    final joint = book.language == 'ja' ? '' : ' ';
    final all = book.sentences;
    return <BookTextPiece>[
      for (final (index, chapter) in book.chapters.indexed) ...[
        if (!chapter.titleSpoken)
          BookTextPiece._(
            first: chapter.firstSentence,
            sentences: const <BookSentence>[],
            joint: joint,
            title: chapter.title,
            isHeading: true,
            startsChapter: index > 0,
          ),
        ..._paragraphs(all, chapter, joint, isFirst: index == 0),
      ],
    ];
  }

  static Iterable<BookTextPiece> _paragraphs(
    List<BookSentence> all,
    BookChapter chapter,
    String joint, {
    required bool isFirst,
  }) sync* {
    var start = chapter.firstSentence;
    var isTitle = chapter.titleSpoken;
    while (start < chapter.end) {
      final paragraph = all[start].paragraph;
      var end = start;
      var letters = 0;
      do {
        letters += all[end].text.length;
        end++;
      } while (end < chapter.end &&
          all[end].paragraph == paragraph &&
          end - start < _maxSentences &&
          letters + all[end].text.length <= _maxLetters);
      yield BookTextPiece._(
        first: start,
        sentences: all.sublist(start, end),
        joint: joint,
        isHeading: isTitle,
        startsChapter: isTitle && !isFirst,
        endsParagraph: end == chapter.end || all[end].paragraph != paragraph,
      );
      isTitle = false;
      start = end;
    }
  }

  final int first;
  final List<BookSentence> sentences;

  /// What stands between two sentences.
  final String joint;

  /// Set when it is only shown.
  final String? title;

  final bool isHeading;
  final bool startsChapter;
  final bool endsParagraph;

  int get end => first + sentences.length;
}
