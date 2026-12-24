import 'package:book_reader/src/pdf_book.dart';
import 'package:book_reader/src/pdf_drop_capitals.dart';
import 'package:book_reader/src/pdf_rows.dart';

final RegExp _word = RegExp(r'[\p{L}\p{N}]+', unicode: true);

final RegExp sentenceEnd = RegExp(r'''[.!?…:]["'»”’)\]]*$''');

final RegExp _hyphenEnd = RegExp(r'[\p{L}\p{N}][-\u2010\u2011]$', unicode: true);

final RegExp _upperOrDigit = RegExp(r'^[\p{Lu}\p{N}]', unicode: true);

/// The words of [text] in lower case.
String wordsOf(String text) => _word.allMatches(text.toLowerCase()).map((m) => m[0]).join(' ');

/// The paragraphs that the lines of the book make.
final class Paragraphs {
  Paragraphs._();

  /// Joins the lines of [blocks]. The headings of the chapters in [entries] stand alone.
  factory Paragraphs.of(List<Block> blocks, List<PdfOutlineEntry> entries) {
    final result = Paragraphs._();
    final headings = <int, List<String>>{};
    for (final entry in entries) {
      (headings[entry.page] ??= <String>[]).add(wordsOf(entry.title));
    }

    // The sizes of the text, to tell what differs from them.
    final pitches = <double>[];
    final heights = <double>[];
    final lefts = <(int, int), List<double>>{};
    final rights = <(int, int), List<double>>{};
    for (final (:page, :column, :lines) in blocks) {
      var left = lines.first.left;
      var right = lines.first.right;
      for (final (index, line) in lines.indexed) {
        heights.add(line.height);
        if (line.left < left) left = line.left;
        if (line.right > right) right = line.right;
        if (index > 0 && line.top > lines[index - 1].top) {
          pitches.add(line.top - lines[index - 1].top);
        }
      }
      (lefts[(page % 2, column)] ??= <double>[]).add(left);
      (rights[(page % 2, column)] ??= <double>[]).add(right);
    }
    final height = median(heights);
    final pitch = pitches.length < 3 ? height * 1.2 : median(pitches);
    // Left and right pages have margins of their own.
    final leftMargins = lefts.map((key, value) => MapEntry(key, median(value)));
    final rightMargins = rights.map((key, value) => MapEntry(key, median(value)));

    // The paragraph being joined, a piece for each line.
    final text = <String>[];
    String? previous;
    PdfLine? last;
    var lastPage = 0;
    var lastIsFull = false;
    var lastIsHeading = false;
    var startPage = 0;
    // Where the drop capital ends that the lines now read stand beside.
    var capitalBottom = 0.0;

    void end() {
      if (text.isEmpty) return;
      result.texts.add(text.join());
      result.pages.add(startPage);
      text.clear();
    }

    for (final (:page, :column, :lines) in blocks) {
      final margin = leftMargins[(page % 2, column)]!;
      final rightMargin = rightMargins[(page % 2, column)]!;
      for (final (index, line) in lines.indexed) {
        final current = line.text.trim();
        final words = wordsOf(current);
        final isHeading = words.isNotEmpty && (headings[page]?.contains(words) ?? false);
        final before = previous;
        final lineBefore = last;
        var starts = before == null || lineBefore == null;
        if (!starts) {
          final endsSentence = sentenceEnd.hasMatch(before);
          final beside = page == lastPage && index > 0 && line.top < capitalBottom - height / 2;
          final indented =
              !beside &&
              line.left - margin > height * 0.8 &&
              !(lastIsFull && (line.left - lineBefore.left).abs() < height / 2);
          final taller =
              !beside && (line.height > height * 1.4 || lineBefore.height > height * 1.4);
          final newBlock = index == 0;
          starts =
              isHeading ||
              lastIsHeading ||
              indented ||
              (taller && (line.height - lineBefore.height).abs() > height * 0.2) ||
              (!newBlock && line.top - lineBefore.top > pitch * 1.5) ||
              (newBlock && endsSentence && !lastIsFull) ||
              (page != lastPage && endsSentence && headings.containsKey(page));
          // A word cut in two is not parted.
          if (before.endsWith('\u00AD') || (!isHeading && _hyphenEnd.hasMatch(before))) {
            starts = false;
          }
        }

        if (starts) {
          end();
          startPage = page;
          if (isHeading) result.headings[(page, words)] ??= result.texts.length;
          text.add(current);
        } else if (before!.endsWith('\u00AD')) {
          _glue(text, current, drop: 1);
        } else if (_hyphenEnd.hasMatch(before)) {
          _glue(text, current, drop: _upperOrDigit.hasMatch(current) ? 0 : 1);
        } else {
          text
            ..add(' ')
            ..add(current);
        }

        if (line.height > height * dropCapitalHeight) {
          capitalBottom = line.top + line.height;
        } else if (page != lastPage || index == 0) {
          capitalBottom = 0;
        }
        previous = current;
        last = line;
        lastPage = page;
        lastIsFull = line.right >= rightMargin - height * 2;
        lastIsHeading = isHeading;
      }
    }
    end();
    return result;
  }

  /// Adds [next] to [text] without a space, the [drop] last characters of it gone.
  static void _glue(List<String> text, String next, {required int drop}) {
    text
      ..last = text.last.substring(0, text.last.length - drop)
      ..add(next);
  }

  final List<String> texts = <String>[];

  /// The page each of [texts] starts on.
  final List<int> pages = <int>[];

  /// The paragraph that is the heading of a chapter, by its page and words.
  final Map<(int, String), int> headings = <(int, String), int>{};
}
