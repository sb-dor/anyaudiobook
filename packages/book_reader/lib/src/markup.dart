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
    _withoutDoctype(source.trimLeft()),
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

const String _doctype = '<!DOCTYPE';

/// [source] without its document type. Nothing in one is ever used, and the parser takes
/// quadratic time on a broken one, so it is cut out here, in one pass.
String _withoutDoctype(String source) {
  final start = source.indexOf(_doctype);
  if (start < 0) return source;
  String? quote;
  var brackets = 0;
  for (var i = start + _doctype.length; i < source.length; i++) {
    final char = source[i];
    if (quote != null) {
      if (char == quote) quote = null;
    } else if (source.startsWith('<!--', i)) {
      final end = source.indexOf('-->', i + 4);
      if (end < 0) break;
      i = end + 2;
    } else if (char == '"' || char == "'") {
      quote = char;
    } else if (char == '[') {
      brackets++;
    } else if (char == ']') {
      brackets--;
    } else if (char == '>' && brackets <= 0) {
      final rest = source.substring(i + 1);
      // A second one is no XML, and the parser must not meet it.
      if (rest.contains(_doctype)) break;
      return source.substring(0, start) + rest;
    }
  }
  throw const FormatException('broken document type');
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

/// The longest name of a tag or an attribute in a page of HTML, and the longest value written
/// without quotes.
const int _maxNameLength = 256;
const int _maxBareValueLength = 4096;

/// The most tags in a page of HTML that has tables: content misplaced in one costs the HTML
/// parser quadratic time.
const int _maxTagsWithTables = 50000;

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

final RegExp _tagStart = RegExp('<(/?)(?=[A-Za-z])');

/// The HTML parser takes quadratic time or memory for some kinds of broken pages: endless
/// nesting, formatting left open over many blocks, endless names and misplaced content in tables.
/// All are bounded here, in one pass, before it runs.
void _checkTagSoup(String source) {
  final open = <String, int>{};
  var depth = 0;
  var formatting = 0;
  var reopened = 0;
  var tags = 0;
  var tables = false;
  for (final (:name, :closing, :empty) in _tags(source)) {
    tags++;
    tables = tables || name == 'table';
    if (_flatTags.contains(name)) {
      reopened += formatting;
    } else if (closing) {
      final count = open[name] ?? 0;
      if (count == 0) continue;
      open[name] = count - 1;
      depth--;
      if (_formattingTags.contains(name)) formatting--;
    } else if (!empty) {
      open[name] = (open[name] ?? 0) + 1;
      depth++;
      if (_formattingTags.contains(name)) {
        formatting++;
      } else {
        reopened += formatting;
      }
    }
    if (depth > _maxDepth || reopened > _maxNodes ~/ 3 || (tables && tags > _maxTagsWithTables)) {
      throw const BookProblemException(BookProblem.damaged);
    }
  }
}

/// The tags of [source]: the name of each in lower case, whether it closes, and whether it is
/// written empty (`<a/>`). Throws for a name longer than [_maxNameLength].
Iterable<({String name, bool closing, bool empty})> _tags(String source) sync* {
  // A quote with no second one stays ordinary, and is not looked for again.
  final unpaired = <String>{};
  var next = 0;
  for (final start in _tagStart.allMatches(source)) {
    if (start.start < next) continue;
    String? name;
    // Where the name or value being read starts, and which of the two it is.
    var word = start.end;
    var isValue = false;
    var i = start.end;
    for (; i < source.length; i++) {
      final char = source[i];
      if (char == '<' || char == '>') break;
      if (char == ' ' ||
          char == '\n' ||
          char == '\t' ||
          char == '\r' ||
          (char == '/' && !isValue)) {
        name ??= source.substring(start.end, i).toLowerCase();
        if (i > word) isValue = false;
        word = i + 1;
      } else if (char == '=' && !isValue) {
        isValue = true;
        word = i + 1;
      } else if (isValue && i == word && (char == '"' || char == "'") && !unpaired.contains(char)) {
        final end = source.indexOf(char, i + 1);
        if (end < 0) {
          unpaired.add(char);
        } else {
          i = end;
          word = end + 1;
          isValue = false;
        }
      } else if (i - word >= (isValue ? _maxBareValueLength : _maxNameLength)) {
        throw const BookProblemException(BookProblem.damaged);
      }
    }
    name ??= source.substring(start.end, i).toLowerCase();
    next = i;
    yield (name: name, closing: start[1] == '/', empty: source[i - 1] == '/');
  }
}
