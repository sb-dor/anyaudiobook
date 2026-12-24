import 'package:book_reader/src/book_problem.dart';
import 'package:html/dom.dart' as dom;
import 'package:html/parser.dart' as html;
import 'package:xml/xml.dart' show XmlDefaultEntityMapping;
import 'package:xml/xml_events.dart';

/// How deep elements may nest. Books nest a few dozen deep; the limit keeps every walk of the
/// tree, recursive ones too, from overflowing the stack.
const int _maxDepth = 256;

/// The most elements and runs of text one file may hold: several times the longest books.
const int _maxNodes = 3000000;

sealed class MarkupNode {
  const MarkupNode();
}

final class MarkupText extends MarkupNode {
  const MarkupText(this.text);

  final String text;
}

/// An element of an XML or HTML file, its names without their prefixes: `w:p` is `p`.
final class MarkupElement extends MarkupNode {
  MarkupElement(this.name, [this.attributes = const <String, String>{}]);

  final String name;
  final Map<String, String> attributes;
  final List<MarkupNode> children = <MarkupNode>[];

  /// The child elements, those called [name] when it is given.
  Iterable<MarkupElement> elements([String? name]) =>
      children.whereType<MarkupElement>().where((child) => name == null || child.name == name);

  MarkupElement? child(String name) => elements(name).firstOrNull;

  /// Every element called [name] below this one, in the order of the file.
  Iterable<MarkupElement> descendants(String name) sync* {
    for (final child in elements()) {
      if (child.name == name) yield child;
      yield* child.descendants(name);
    }
  }

  /// All the text below this element.
  String get text {
    final buffer = StringBuffer();
    _writeText(buffer);
    return buffer.toString();
  }

  void _writeText(StringBuffer buffer) {
    for (final child in children) {
      switch (child) {
        case MarkupText(:final text):
          buffer.write(text);
        case MarkupElement():
          child._writeText(buffer);
      }
    }
  }
}

String _localName(String name) => name.substring(name.indexOf(':') + 1);

/// The root element of the well-formed XML [source].
///
/// Entities a file declares for itself are neither expanded nor fetched: they stay as written.
/// Throws [FormatException] (`XmlException` is one) for anything that is not well formed, or is
/// nested or large beyond the limits.
MarkupElement parseXml(String source) {
  MarkupElement? root;
  final open = <MarkupElement>[];
  var nodes = 0;

  for (final event in parseEvents(
    source.trimLeft(),
    entityMapping: const XmlDefaultEntityMapping.html5(),
    validateNesting: true,
    validateDocument: true,
  )) {
    if (++nodes > _maxNodes) throw const FormatException('too many nodes');
    switch (event) {
      case XmlStartElementEvent(:final name, :final attributes, :final isSelfClosing):
        final element = MarkupElement(_localName(name), <String, String>{
          for (final attribute in attributes)
            if (!attribute.name.startsWith('xmlns')) _localName(attribute.name): attribute.value,
        });
        open.lastOrNull?.children.add(element);
        root ??= element;
        if (!isSelfClosing) {
          if (open.length >= _maxDepth) throw const FormatException('nested too deep');
          open.add(element);
        }
      case XmlEndElementEvent():
        open.removeLast();
      case XmlTextEvent(:final value):
        open.lastOrNull?.children.add(MarkupText(value));
      case XmlCDATAEvent(:final value):
        open.lastOrNull?.children.add(MarkupText(value));
      case XmlCommentEvent() || XmlDeclarationEvent() || XmlDoctypeEvent() || XmlProcessingEvent():
        break;
    }
  }
  return root!;
}

/// A page of a book: XHTML as it should be, or the tag soup it sometimes is.
MarkupElement parsePage(String source) {
  try {
    return parseXml(source);
  } on FormatException {
    return _parseHtml(source);
  }
}

MarkupElement _parseHtml(String source) {
  _checkTagSoup(source);
  final dom.Element? root;
  try {
    root = html.parse(source).documentElement;
    // The parser of another package on a broken file: whatever it throws, the file is the cause.
  } on Object {
    throw const BookProblemException(BookProblem.damaged);
  }
  if (root == null) throw const BookProblemException(BookProblem.damaged);
  return _convert(root, 0);
}

MarkupElement _convert(dom.Element source, int depth) {
  if (depth >= _maxDepth) throw const BookProblemException(BookProblem.damaged);
  final element = MarkupElement(_localName(source.localName ?? ''), <String, String>{
    for (final MapEntry(:key, :value) in source.attributes.entries) _localName('$key'): value,
  });
  for (final node in source.nodes) {
    if (node is dom.Element) {
      element.children.add(_convert(node, depth + 1));
    } else if (node is dom.Text) {
      element.children.add(MarkupText(node.data));
    }
  }
  return element;
}

final RegExp _tag = RegExp('<(/?)([A-Za-z][A-Za-z0-9:-]*)[^<>]*?(/?)>');

/// Elements with no content, and those the HTML parser closes by itself: neither adds depth.
const Set<String> _flatTags = <String>{
  'area', 'base', 'br', 'col', 'embed', 'hr', 'img', 'input', 'link', 'meta', 'param', 'source', //
  'track', 'wbr', 'p', 'li', 'dt', 'dd', 'tr', 'td', 'th', 'option', 'tbody', 'thead', 'tfoot',
};

/// Elements the HTML parser reopens inside every following block when they were left open.
const Set<String> _formattingTags = <String>{
  'a',
  'b',
  'big',
  'code',
  'em',
  'font',
  'i',
  'nobr',
  's',
  'small',
  'strike',
  'strong',
  'tt',
  'u', //
};

/// The HTML parser takes quadratic time and memory for endless nesting and for formatting left
/// open over many paragraphs, so both are bounded before it runs.
void _checkTagSoup(String source) {
  final open = <String, int>{};
  var depth = 0;
  var formatting = 0;
  var reopened = 0;
  for (final match in _tag.allMatches(source)) {
    final name = match[2]!.toLowerCase();
    if (_flatTags.contains(name)) {
      reopened += formatting;
    } else if (match[1] == '/') {
      final count = open[name] ?? 0;
      if (count == 0) continue;
      open[name] = count - 1;
      depth--;
      if (_formattingTags.contains(name)) formatting--;
    } else if (match[3] != '/') {
      open[name] = (open[name] ?? 0) + 1;
      depth++;
      if (_formattingTags.contains(name)) {
        formatting++;
      } else {
        reopened += formatting;
      }
    }
    if (depth > _maxDepth || reopened > _maxNodes ~/ 3) {
      throw const BookProblemException(BookProblem.damaged);
    }
  }
}
