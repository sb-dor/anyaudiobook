import 'package:xml/xml.dart' show XmlDefaultEntityMapping;
import 'package:xml/xml_events.dart';

/// How deep elements may nest. Books nest a few dozen deep; the limit keeps every walk of the
/// tree, recursive ones too, from overflowing the stack.
const int maxDepth = 256;

/// The most elements and runs of text one file may hold: several times the longest books.
const int maxNodes = 3000000;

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

/// [name] without its prefix.
String localName(String name, {bool lowerCase = false}) {
  final local = name.substring(name.indexOf(':') + 1);
  return lowerCase ? local.toLowerCase() : local;
}

/// The attributes of an element by their names without prefixes. Of two with the same name, the
/// one without a prefix stays: `l:type` must not replace `type`.
Map<String, String> attributesByName(
  Iterable<(String, String)> attributes, {
  bool lowerCase = false,
}) {
  final result = <String, String>{};
  for (final (written, value) in attributes) {
    if (written == 'xmlns' || written.startsWith('xmlns:')) continue;
    final name = localName(written, lowerCase: lowerCase);
    if (written.contains(':')) {
      result.putIfAbsent(name, () => value);
    } else {
      result[name] = value;
    }
  }
  return result;
}

/// The root element of the well-formed XML [source].
///
/// Entities a file declares for itself are neither expanded nor fetched: they stay as written.
/// Throws [FormatException] (`XmlException` is one) for anything that is not well formed, or is
/// nested or large beyond the limits. With [lowerCase], names are given in lower case, as in the
/// pages of books, where `<P>` is `<p>`.
MarkupElement parseXml(String source, {bool lowerCase = false}) {
  MarkupElement? root;
  final open = <MarkupElement>[];
  var nodes = 0;

  for (final event in parseEvents(
    _withoutDoctype(source.trimLeft()),
    entityMapping: const XmlDefaultEntityMapping.html5(),
    validateNesting: true,
    validateDocument: true,
  )) {
    if (++nodes > maxNodes) throw const FormatException('too many nodes');
    switch (event) {
      case XmlStartElementEvent(:final name, :final attributes, :final isSelfClosing):
        final element = MarkupElement(
          localName(name, lowerCase: lowerCase),
          attributesByName(<(String, String)>[
            for (final attribute in attributes) (attribute.name, attribute.value),
          ], lowerCase: lowerCase),
        );
        open.lastOrNull?.children.add(element);
        root ??= element;
        if (!isSelfClosing) {
          if (open.length >= maxDepth) throw const FormatException('nested too deep');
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
