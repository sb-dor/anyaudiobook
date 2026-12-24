import 'package:book_reader/src/block_text.dart';
import 'package:book_reader/src/markup.dart';
import 'package:html/dom.dart' as dom;
import 'package:html/parser.dart' as html;
import 'package:xml/xml.dart' show XmlDefaultEntityMapping;

/// A page of a book: XHTML as it should be, or the tag soup it sometimes is. Its names are in
/// lower case.
///
/// What is not well-formed is read as HTML, the elements called [ownNames] as ordinary ones that
/// HTML knows nothing about. What HTML would take too long on is read with its tags stripped: the
/// words all stay, the structure is lost.
MarkupElement parsePage(String source, {Set<String> ownNames = const <String>{}}) {
  try {
    return parseXml(source, lowerCase: true);
  } on FormatException {
    return _parseHtml(source, ownNames) ?? _stripped(source);
  }
}

/// Before a name in [parsePage]'s `ownNames`, while the HTML parser reads it.
const String _own = 'x-';

/// The longest name of a tag or an attribute, and the longest value written without quotes: the
/// HTML parser takes quadratic time over longer ones.
const int _maxNameLength = 256;
const int _maxBareValueLength = 4096;

/// The most tags inside tables: content misplaced in one costs the HTML parser quadratic time.
const int _maxTagsInTables = 50000;

/// Elements that hide or swallow all they hold. One that is never closed would take the rest of
/// the page with it, so its tag is left out. `plaintext` cannot be closed at all.
const Set<String> _swallowingTags = <String>{
  'iframe', 'math', 'nav', 'noembed', 'noframes', 'noscript', 'plaintext', 'script', 'select', //
  'style', 'svg', 'template', 'textarea', 'title', 'xmp',
};

/// Elements with no content.
const Set<String> _voidTags = <String>{
  'area', 'base', 'br', 'col', 'embed', 'hr', 'image', 'img', 'input', 'link', 'meta', 'param', //
  'source', 'track', 'wbr',
};

/// Elements the HTML parser closes by itself: they add no depth.
const Set<String> _closedByParser = <String>{
  'p', 'li', 'dt', 'dd', 'tr', 'td', 'th', 'option', 'tbody', 'thead', 'tfoot', //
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

final RegExp _tagName = RegExp(r'<(/?)([A-Za-z][^\s/<>]*)');
final RegExp _attribute = RegExp(
  r'''[\s/]*([^\s/<>][^\s/<>=]*)(?:\s*=\s*(?:"[^"]*"|'[^']*'|([^\s<>]*)))?''',
);
final RegExp _tagEnd = RegExp(r'[\s/]*>');

/// A tag as the HTML parser would take it: where it starts and ends, and where its name ends.
typedef _Tag = ({
  String name,
  int start,
  int nameEnd,
  int end,
  bool closing,
  bool empty,
  bool tooLong,
});

/// The tags of [source], in one pass.
Iterable<_Tag> _tags(String source) sync* {
  var next = 0;
  for (final open in _tagName.allMatches(source)) {
    if (open.start < next) continue;
    var tooLong = open[2]!.length > _maxNameLength;
    var end = open.end;
    for (
      var attribute = _attribute.matchAsPrefix(source, end);
      attribute != null && attribute.end > end;
      attribute = _attribute.matchAsPrefix(source, end)
    ) {
      tooLong =
          tooLong ||
          attribute[1]!.length > _maxNameLength ||
          (attribute[2]?.length ?? 0) > _maxBareValueLength;
      end = attribute.end;
    }
    final close = _tagEnd.matchAsPrefix(source, end);
    next = close?.end ?? end;
    yield (
      name: open[2]!.toLowerCase(),
      start: open.start,
      nameEnd: open.end,
      end: next,
      closing: open[1] == '/',
      empty: close?[0]?.endsWith('/>') ?? false,
      tooLong: tooLong,
    );
  }
}

/// Where the tags start that open a swallowing element which is never closed.
Set<int> _neverClosed(String source, Set<String> ownNames) {
  final open = <String, List<int>>{};
  for (final (:name, :start, nameEnd: _, end: _, :closing, :empty, tooLong: _) in _tags(source)) {
    if (!_swallowingTags.contains(name) || ownNames.contains(name) || empty) continue;
    if (!closing) {
      (open[name] ??= <int>[]).add(start);
    } else if (name != 'plaintext' && (open[name]?.isNotEmpty ?? false)) {
      open[name]!.removeLast();
    }
  }
  return <int>{for (final starts in open.values) ...starts};
}

/// [source] as HTML reads it rightly, or `null` when the HTML parser would take too long over it
/// (endless names and nesting, formatting left open over many blocks).
///
/// HTML ignores the `/` of `<title/>` and `<script/>` and takes the rest of the page for their
/// text, so every self-closed element gets an end tag.
String? _prepared(String source, Set<String> ownNames) {
  final result = StringBuffer();
  final open = <String, int>{};
  var copied = 0;
  var depth = 0;
  var formatting = 0;
  var reopened = 0;
  var tags = 0;
  var inTables = 0;
  final leftOut = _neverClosed(source, ownNames);
  for (final tag in _tags(source)) {
    final (:name, :start, :nameEnd, :end, :closing, :empty, :tooLong) = tag;
    tags++;
    if ((open['table'] ?? 0) > 0) inTables++;
    if (leftOut.contains(start)) {
      result.write(source.substring(copied, start));
      copied = end;
      continue;
    }
    final written = ownNames.contains(name) ? '$_own$name' : name;
    if (written != name) {
      result
        ..write(source.substring(copied, start))
        ..write(closing ? '</$written' : '<$written');
      copied = nameEnd;
    }
    if (empty && !closing && !_voidTags.contains(name)) {
      result
        ..write(source.substring(copied, end - 2))
        ..write('></$written>');
      copied = end;
    } else if (_closedByParser.contains(name) || _voidTags.contains(name)) {
      reopened += formatting;
    } else if (closing) {
      final count = open[name] ?? 0;
      if (count == 0) continue;
      open[name] = count - 1;
      depth--;
      if (_formattingTags.contains(name)) formatting--;
    } else {
      open[name] = (open[name] ?? 0) + 1;
      depth++;
      if (_formattingTags.contains(name)) {
        formatting++;
      } else {
        reopened += formatting;
      }
    }
    if (tooLong ||
        depth > maxDepth ||
        tags > maxNodes ~/ 3 ||
        reopened > maxNodes ~/ 3 ||
        inTables > _maxTagsInTables) {
      return null;
    }
  }
  result.write(source.substring(copied));
  return result.toString();
}

/// `null` when the HTML parser cannot be given [source], or fails on it.
MarkupElement? _parseHtml(String source, Set<String> ownNames) {
  final prepared = _prepared(source, ownNames);
  if (prepared == null) return null;
  try {
    final root = html.parse(prepared).documentElement;
    return root == null ? null : _convert(root, 0);
    // The parser of another package on a broken file: whatever it throws, the file is the cause.
  } on Object {
    return null;
  }
}

MarkupElement _convert(dom.Element source, int depth) {
  if (depth >= maxDepth) throw const FormatException('nested too deep');
  final name = localName(source.localName ?? '', lowerCase: true);
  final element = MarkupElement(
    name.startsWith(_own) ? name.substring(_own.length) : name,
    attributesByName(<(String, String)>[
      for (final MapEntry(:key, :value) in source.attributes.entries) ('$key', value),
    ], lowerCase: true),
  );
  for (final node in source.nodes) {
    if (node is dom.Element) {
      element.children.add(_convert(node, depth + 1));
    } else if (node is dom.Text) {
      element.children.add(MarkupText(node.data));
    }
  }
  return element;
}

/// Comments and declarations, closed or running to the end of the page.
final RegExp _aside = RegExp(r'<!--[\s\S]*?(?:-->|$)|<[!?][^>]*>?');

/// Elements whose content is not text of the page.
const Set<String> _rawTags = <String>{'script', 'style', 'title'};

/// The text of [source] with its tags taken out, a paragraph for each line and block.
MarkupElement _stripped(String source) {
  final page = source.replaceAll(_aside, '');
  final text = StringBuffer();
  // Raw elements that are never closed: looked for once.
  final unclosed = <String>{};
  var copied = 0;
  for (final (:name, :start, nameEnd: _, :end, :closing, :empty, tooLong: _) in _tags(page)) {
    if (start < copied) continue;
    text.write(page.substring(copied, start));
    if (blockNames.contains(name) || name == 'br') text.write('\n');
    copied = end;
    if (_rawTags.contains(name) && !closing && !empty && !unclosed.contains(name)) {
      final close = RegExp('</$name', caseSensitive: false).allMatches(page, end).firstOrNull;
      if (close == null) {
        unclosed.add(name);
      } else {
        copied = close.start;
      }
    }
  }
  text.write(page.substring(copied));

  final body = MarkupElement('body');
  for (final line in text.toString().split('\n')) {
    if (line.trim().isEmpty) continue;
    body.children.add(
      MarkupElement('p')
        ..children.add(MarkupText(const XmlDefaultEntityMapping.html5().decode(line))),
    );
  }
  return MarkupElement('html')..children.add(body);
}
