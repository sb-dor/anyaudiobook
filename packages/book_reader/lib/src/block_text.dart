import 'package:book_reader/src/markup.dart';

/// The elements of XHTML and FB2 whose text stands apart from what is around it.
const Set<String> blockNames = <String>{
  'address', 'article', 'aside', 'blockquote', 'body', 'br', 'caption', 'center', 'dd', 'div', //
  'dl', 'dt', 'figcaption', 'figure', 'footer', 'h1', 'h2', 'h3', 'h4', 'h5', 'h6', 'header', 'hr',
  'li', 'main', 'ol', 'p', 'pre', 'section', 'table', 'tbody', 'td', 'tfoot', 'th', 'thead', 'tr',
  'ul', 'annotation', 'cite', 'date', 'empty-line', 'epigraph', 'poem', 'stanza', 'subtitle',
  'text-author', 'title', 'v',
};

/// Gathers the paragraphs of XHTML and FB2 elements.
final class BlockText {
  BlockText({required this.skip, this.anchorsWanted = const <String>{}});

  /// Whether an element and all in it are not to be read.
  final bool Function(MarkupElement element) skip;

  /// The ids whose place is noted in [anchors]; a paragraph is cut there.
  final Set<String> anchorsWanted;

  /// Each with its white space as written.
  final List<String> paragraphs = <String>[];

  /// Which paragraph follows each wanted id.
  final Map<String, int> anchors = <String, int>{};

  final StringBuffer _buffer = StringBuffer();

  /// Adds the paragraphs of [element].
  void add(MarkupElement element) {
    _walk(element);
    end();
  }

  /// Ends the paragraph being gathered.
  void end() {
    final text = _buffer.toString();
    if (text.trim().isNotEmpty) paragraphs.add(text);
    _buffer.clear();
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
    final block = blockNames.contains(element.name);
    if (block) end();
    for (final child in element.children) {
      switch (child) {
        case MarkupText(:final text):
          _buffer.write(text);
        case MarkupElement():
          _walk(child);
      }
    }
    if (block) end();
  }
}

/// The paragraphs of [element], all of it.
List<String> paragraphsOf(MarkupElement element, {bool Function(MarkupElement element)? skip}) =>
    (BlockText(skip: skip ?? (_) => false)..add(element)).paragraphs;
