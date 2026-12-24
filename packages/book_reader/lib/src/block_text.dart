import 'package:book_reader/src/markup.dart';

/// The elements of XHTML and FB2 whose text stands apart from what is around it.
const Set<String> blockNames = <String>{
  'address', 'article', 'aside', 'blockquote', 'body', 'caption', 'center', 'dd', 'div', 'dl', //
  'dt', 'figcaption', 'figure', 'footer', 'h1', 'h2', 'h3', 'h4', 'h5', 'h6', 'header', 'hr', 'li',
  'main', 'ol', 'p', 'pre', 'section', 'table', 'tbody', 'td', 'tfoot', 'th', 'thead', 'tr', 'ul',
  'annotation', 'cite', 'date', 'empty-line', 'epigraph', 'poem', 'stanza', 'subtitle',
  'text-author', 'title', 'v',
};

/// The elements whose lines are headings.
const Set<String> _headingNames = <String>{
  'h1', 'h2', 'h3', 'h4', 'h5', 'h6', 'title', 'subtitle', //
};

/// Titles of several lines are joined with a full stop unless a line ends with a mark.
final RegExp _endsWithMark = RegExp(r'[.!?…:;,—–-]$');

/// Gathers the paragraphs of XHTML and FB2 elements.
///
/// One `<br>` is a space, two in a row end the paragraph; in a heading or a title each ends a line.
final class BlockText {
  BlockText({required this.skip, this.anchorsWanted = const <String>{}, this.isTitle = false});

  /// Whether an element and all in it are not to be read.
  final bool Function(MarkupElement element) skip;

  /// The ids whose place is noted in [anchors]; a paragraph is cut there.
  final Set<String> anchorsWanted;

  /// Whether all that is added is a title.
  final bool isTitle;

  /// Each with its white space as written.
  final List<String> paragraphs = <String>[];

  /// Which of [paragraphs] are lines of headings.
  final Set<int> headings = <int>{};

  /// Which paragraph follows each wanted id.
  final Map<String, int> anchors = <String, int>{};

  final StringBuffer _buffer = StringBuffer();
  int _inHeading = 0;

  /// Whether a `<br>` was met with no text after it yet.
  bool _broken = false;

  /// Adds the paragraphs of [element].
  void add(MarkupElement element) {
    _walk(element);
    end();
  }

  /// Ends the paragraph being gathered.
  void end() {
    final text = _buffer.toString();
    if (text.trim().isNotEmpty) {
      if (_inHeading > 0) headings.add(paragraphs.length);
      paragraphs.add(text);
    }
    _buffer.clear();
    _broken = false;
  }

  void _walk(MarkupElement element) {
    if (anchorsWanted.isNotEmpty) {
      for (final id in <String?>[element.attributes['id'], element.attributes['name']]) {
        if (id != null && anchorsWanted.contains(id) && !anchors.containsKey(id)) {
          end();
          anchors[id] = paragraphs.length;
        }
      }
    }
    if (skip(element)) return;
    if (element.name == 'br') {
      if (isTitle || _inHeading > 0 || _broken) {
        end();
      } else {
        _buffer.write(' ');
        _broken = true;
      }
      return;
    }
    final block = blockNames.contains(element.name);
    final heading = _headingNames.contains(element.name);
    if (block) end();
    if (heading) _inHeading++;
    for (final child in element.children) {
      switch (child) {
        case MarkupText(:final text):
          if (text.trim().isNotEmpty) _broken = false;
          _buffer.write(text);
        case MarkupElement():
          _walk(child);
      }
    }
    if (block) end();
    if (heading) _inHeading--;
  }
}

/// The lines of the title in [element].
List<String> titleLines(MarkupElement element, {required bool Function(MarkupElement) skip}) =>
    (BlockText(skip: skip, isTitle: true)..add(element)).paragraphs;

/// [lines] of a title as one.
String joinTitle(Iterable<String> lines) {
  final title = StringBuffer();
  var previous = '';
  for (final line in lines) {
    final next = line.trim();
    if (next.isEmpty) continue;
    if (previous.isNotEmpty) title.write(_endsWithMark.hasMatch(previous) ? ' ' : '. ');
    title.write(previous = next);
  }
  return title.toString();
}

/// How many of the paragraphs from [start] on, up to [end], are [headings].
int leadingHeadings(Set<int> headings, int start, int end) {
  var count = 0;
  while (start + count < end && headings.contains(start + count)) {
    count++;
  }
  return count;
}
