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
/// words all stay, and of the structure only the elements called [kept].
MarkupElement parsePage(
  String source, {
  Set<String> ownNames = const <String>{},
  Set<String> kept = const <String>{},
}) {
  try {
    return parseXml(source, lowerCase: true);
  } on FormatException {
    final page = _withoutUnclosedComments(source);
    return _parseHtml(page, ownNames) ?? _stripped(page, ownNames, kept);
  }
}

/// [source] without the mark of a comment that is never closed, which would hide all after it.
String _withoutUnclosedComments(String source) {
  final closed = source.lastIndexOf('-->');
  final open = source.indexOf('<!--', closed + 1);
  return open < 0
      ? source
      : source.substring(0, open) + source.substring(open).replaceAll('<!--', '');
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

/// The start of a comment, else of a tag.
final RegExp _tagName = RegExp(r'<(?:!--|(/?)([A-Za-z][^\s/<>]*))');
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

/// Elements whose content is no markup: what looks like a tag in it is none.
const Set<String> _codeTags = <String>{'script', 'style'};

/// The tags of [source], in one pass, those inside comments, scripts and styles left out; an
/// element called one of [ownNames] is neither. Comments must be closed.
Iterable<_Tag> _tags(String source, Set<String> ownNames) sync* {
  var next = 0;
  // Code elements that are never closed: their end is looked for once.
  final unclosed = <String>{};
  for (final open in _tagName.allMatches(source)) {
    if (open.start < next) continue;
    if (open[2] == null) {
      final end = source.indexOf('-->', open.start + 2);
      if (end >= 0) next = end + 3;
      continue;
    }
    final name = open[2]!.toLowerCase();
    var tooLong = name.length > _maxNameLength;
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
    final closing = open[1] == '/';
    final empty = close?[0]?.endsWith('/>') ?? false;
    yield (
      name: name,
      start: open.start,
      nameEnd: open.end,
      end: next,
      closing: closing,
      empty: empty,
      tooLong: tooLong,
    );
    final isCode = _codeTags.contains(name) && !ownNames.contains(name);
    if (isCode && !closing && !empty && !unclosed.contains(name)) {
      final code = RegExp('</$name', caseSensitive: false).allMatches(source, next).firstOrNull;
      if (code == null) {
        unclosed.add(name);
      } else {
        next = code.start;
      }
    }
  }
}

/// Where the tags start that open a swallowing element which is never closed.
Set<int> _neverClosed(String source, Set<String> ownNames) {
  final open = <String, List<int>>{};
  for (final (:name, :start, nameEnd: _, end: _, :closing, :empty, tooLong: _) in _tags(
    source,
    ownNames,
  )) {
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
  var inNote = false;
  for (final tag in _tags(source, ownNames)) {
    final (:name, :start, :nameEnd, :end, :closing, :empty, :tooLong) = tag;
    // A note mark that is never closed would take all after it: it ends where its block does.
    if (inNote && blockNames.contains(name)) {
      result
        ..write(source.substring(copied, start))
        ..write('</a>');
      copied = start;
      inNote = false;
      if ((open['a'] ?? 0) > 0) {
        open['a'] = open['a']! - 1;
        depth--;
        formatting--;
      }
    }
    if (name == 'a') {
      inNote = !closing && !empty && _noteMark.hasMatch(source.substring(nameEnd, end));
    }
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

/// Comments, and declarations closed or running to the end of the page.
final RegExp _aside = RegExp(r'<!--[\s\S]*?-->|<[!?][^>]*>?');

/// Elements whose content is not text of the page.
const Set<String> _rawTags = <String>{'script', 'style', 'title'};

/// The attribute of a link that marks a footnote, in FB2 or in EPUB.
final RegExp _noteMark = RegExp(
  r'''\btype\s*=\s*["']?[^"'>]*\b(?:note|noteref)\b''',
  caseSensitive: false,
);

/// The name of a body of notes, in an attribute.
final RegExp _bodyName = RegExp(r'''\bname\s*=\s*["']([^"']*)["']''', caseSensitive: false);

/// The text of [source] with its tags taken out, a paragraph for each block. The elements called
/// [kept] stay, those of a body with their names. With any [kept], the source is FB2, and the
/// marks of footnotes are left out too.
MarkupElement _stripped(String source, Set<String> ownNames, Set<String> kept) {
  final page = source.replaceAll(_aside, '');
  final body = MarkupElement('body');
  final open = <MarkupElement>[body];
  MarkupElement? paragraph;
  // A note mark is left out up to its end, or to the next block when it has none.
  var inNote = false;
  void write(String text) {
    if (inNote) return;
    if (paragraph == null) {
      if (text.trim().isEmpty) return;
      open.last.children.add(paragraph = MarkupElement('p'));
    }
    paragraph!.children.add(MarkupText(const XmlDefaultEntityMapping.html5().decode(text)));
  }

  // Raw elements that are never closed: their end is looked for once.
  final unclosed = <String>{};
  var copied = 0;
  final tags = _tags(page, ownNames);
  for (final (:name, :start, :nameEnd, :end, :closing, :empty, tooLong: _) in tags) {
    if (start < copied) continue;
    write(page.substring(copied, start));
    copied = end;
    if (blockNames.contains(name)) inNote = false;
    if (kept.isNotEmpty && name == 'a') {
      inNote = !closing && !empty && _noteMark.hasMatch(page.substring(nameEnd, end));
    }
    if (kept.contains(name)) {
      paragraph = null;
      if (closing) {
        final index = open.lastIndexWhere((element) => element.name == name);
        if (index > 0) open.length = index;
      } else if (!empty && open.length < maxDepth ~/ 2) {
        final noteName = name == 'body'
            ? _bodyName.firstMatch(page.substring(nameEnd, end))?.group(1)
            : null;
        final element = MarkupElement(name, <String, String>{'name': ?noteName});
        open.last.children.add(element);
        open.add(element);
      }
      continue;
    }
    if (blockNames.contains(name)) {
      paragraph = null;
    } else if (name == 'br') {
      paragraph?.children.add(MarkupElement('br'));
    }
    // An element of the format's own, as the style of FB2, holds text.
    if (_rawTags.contains(name) &&
        !ownNames.contains(name) &&
        !closing &&
        !empty &&
        !unclosed.contains(name)) {
      final close = RegExp('</$name', caseSensitive: false).allMatches(page, end).firstOrNull;
      if (close == null) {
        unclosed.add(name);
      } else {
        copied = close.start;
      }
    }
  }
  write(page.substring(copied));
  return MarkupElement('html')..children.add(body);
}
