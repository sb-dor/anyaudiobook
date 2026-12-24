import 'package:meta/meta.dart';

/// A book as it is listened to: its whole text by sentence, and its chapters. Sentences are named by
/// their place in the book.
@immutable
final class ListeningBook {
  ListeningBook({
    required this.id,
    required this.title,
    required this.language,
    required this.voice,
    required this.usesDefaultVoice,
    required this.place,
    required this.chapters,
    required this.sentences,
  });

  final int id;
  final String title;

  /// One of the speech languages, or `na` for the voice to work it out itself.
  final String language;

  /// The voice that reads it.
  final int voice;

  /// Whether [voice] is the default one, as the book has none of its own.
  final bool usesDefaultVoice;

  /// The sentence to go on from, as the book was opened: the first one of a finished book.
  final int place;

  final List<BookChapter> chapters;
  final List<BookSentence> sentences;

  /// How many letters come before each sentence, and before the end of the book.
  late final List<int> _lettersBefore = () {
    var letters = 0;
    return <int>[0, for (final sentence in sentences) letters += sentence.text.length];
  }();

  /// The first sentence of the paragraph after the one of [from]; [from] in the last paragraph.
  int nextParagraph(int from) {
    final paragraph = sentences[from].paragraph;
    for (var next = from + 1; next < sentences.length; next++) {
      if (sentences[next].paragraph != paragraph) return next;
    }
    return from;
  }

  /// The first sentence of the paragraph of [from], or of the one before when [from] is that first
  /// sentence already.
  int previousParagraph(int from) {
    final start = _paragraphStart(from);
    return start < from || start == 0 ? start : _paragraphStart(start - 1);
  }

  int _paragraphStart(int sentence) {
    var start = sentence;
    while (start > 0 && sentences[start - 1].paragraph == sentences[sentence].paragraph) {
      start--;
    }
    return start;
  }

  /// The place among [chapters] of the one that holds [sentence].
  int chapterOf(int sentence) {
    // Chapters without sentences start where the next one does: the last one that fits holds it.
    var (low, high) = (0, chapters.length - 1);
    while (low < high) {
      final middle = (low + high + 1) ~/ 2;
      if (chapters[middle].firstSentence <= sentence) {
        low = middle;
      } else {
        high = middle - 1;
      }
    }
    return low;
  }

  /// Whether [sentence] is the last one of its chapter.
  bool endsChapter(int sentence) => sentence == chapters[chapterOf(sentence)].end - 1;

  /// How long the chapter of [sentence] has been read by the time [sentence] starts, and how long it
  /// goes on from there.
  ({Duration heard, Duration left}) chapterTime(
    int sentence, {
    required double speed,
    required double lettersPerSecond,
  }) {
    final chapter = chapters[chapterOf(sentence)];
    Duration time(int from, int to) => Duration(
      microseconds:
          ((_lettersBefore[to] - _lettersBefore[from]) *
                  Duration.microsecondsPerSecond /
                  (lettersPerSecond * speed))
              .round(),
    );
    return (heard: time(chapter.firstSentence, sentence), left: time(sentence, chapter.end));
  }

  /// The same text after the details of the book have changed.
  ListeningBook withDetails({
    required String title,
    required String language,
    required int voice,
    required bool usesDefaultVoice,
  }) => ListeningBook(
    id: id,
    title: title,
    language: language,
    voice: voice,
    usesDefaultVoice: usesDefaultVoice,
    place: place,
    chapters: chapters,
    sentences: sentences,
  );
}

@immutable
final class BookChapter {
  const BookChapter({
    required this.title,
    required this.titleSpoken,
    required this.firstSentence,
    required this.sentenceCount,
  });

  final String title;

  /// Whether [title] is read aloud: it is then the first sentence of the chapter. A title the app
  /// made up is only shown.
  final bool titleSpoken;

  final int firstSentence;
  final int sentenceCount;

  /// The sentence after its last one.
  int get end => firstSentence + sentenceCount;
}

@immutable
final class BookSentence {
  const BookSentence({required this.text, required this.paragraph});

  final String text;

  /// Its paragraph, counted through the whole book.
  final int paragraph;
}
