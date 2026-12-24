/// A book as it is read aloud, whatever file it came from.
final class BookText {
  const BookText({
    required this.title,
    required this.author,
    required this.language,
    required this.chapters,
  });

  final String title;

  /// `null` when the file names no author.
  final String? author;

  /// One of `speechLanguages`, or `na` for the voice to work it out itself.
  final String language;

  final List<ChapterText> chapters;
}

/// One chapter of a [BookText].
final class ChapterText {
  const ChapterText({required this.title, required this.titleSpoken, required this.paragraphs});

  final String title;

  /// Whether [title] comes from the book and is read aloud: the first paragraph is then the title,
  /// as its only sentence. A title the app made up ("Part 1", a file name) is shown, not spoken.
  final bool titleSpoken;

  /// The sentences of each paragraph.
  final List<List<String>> paragraphs;
}
