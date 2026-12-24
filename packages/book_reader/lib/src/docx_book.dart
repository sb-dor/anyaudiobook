import 'dart:typed_data';

import 'package:book_reader/src/book_problem.dart';
import 'package:book_reader/src/markup.dart';
import 'package:book_reader/src/raw_book.dart';
import 'package:book_reader/src/text_decoding.dart';
import 'package:book_reader/src/zip_book.dart';

/// The names of the first heading style, in lower case. Word writes the English one for its own
/// style in every language; other editors write theirs.
const Set<String> _headingNames = <String>{
  'heading 1', 'заголовок 1', 'überschrift 1', 'titre 1', 'título 1', 'titolo 1', 'kop 1', //
  'nagłówek 1', 'rubrik 1', 'başlık 1', '标题 1', '見出し 1',
};

/// The longest line of styles based on one another that is followed.
const int _maxStyleChain = 20;

/// What holds no text of the book: properties, deleted and moved-away text, and the copy of a
/// text box kept for old editors.
const Set<String> _unread = <String>{'pPr', 'rPr', 'del', 'moveFrom', 'Fallback'};

/// Reads a DOCX: a chapter at each paragraph of the first heading level.
RawBook readDocx(Uint8List bytes) {
  final zip = ZipBook.open(bytes);
  MarkupElement? part(String path) {
    final name = zip.find(path);
    return name == null ? null : parseXml(decodeXml(zip.read(name)!));
  }

  // The package says which part is the document; almost always the usual one.
  final main =
      part('_rels/.rels')
          ?.elements('Relationship')
          .where((link) => link.attributes['Type']?.endsWith('/officeDocument') ?? false)
          .map((link) => zip.find(link.attributes['Target'] ?? ''))
          .nonNulls
          .firstOrNull ??
      'word/document.xml';
  final body = part(main)?.child('body');
  if (body == null) throw const BookProblemException(BookProblem.damaged);
  final properties = part('docProps/core.xml');
  return RawBook(
    title: properties?.child('title')?.text,
    author: properties?.child('creator')?.text,
    language: properties?.child('language')?.text,
    chapters: _chapters(
      _paragraphs(body),
      _headingStyles(part(zip.find('styles.xml', from: main) ?? 'word/styles.xml')),
    ),
  );
}

/// The ids of the styles of the first heading level. The ids differ with the language of the
/// editor; the names and outline levels say what they are.
Set<String> _headingStyles(MarkupElement? styles) {
  final byId = <String, MarkupElement>{
    for (final style in styles?.elements('style') ?? const Iterable<MarkupElement>.empty())
      if (style.attributes['styleId'] case final String id) id: style,
  };

  // A style without a level of its own has that of the style it is based on.
  bool isHeading(MarkupElement first) {
    MarkupElement? style = first;
    for (var steps = 0; style != null && steps < _maxStyleChain; steps++) {
      if (_headingNames.contains(style.child('name')?.attributes['val']?.toLowerCase()))
        return true;
      final level = style.child('pPr')?.child('outlineLvl')?.attributes['val'];
      if (level != null) return level == '0';
      style = byId[style.child('basedOn')?.attributes['val']];
    }
    return false;
  }

  return <String>{
    'heading1',
    for (final MapEntry(:key, :value) in byId.entries)
      if (isHeading(value)) key.toLowerCase(),
  };
}

bool _isTopOutline(MarkupElement? properties) =>
    properties?.child('outlineLvl')?.attributes['val'] == '0';

/// Every paragraph under [element], in tables and content controls too.
Iterable<MarkupElement> _paragraphs(MarkupElement element) sync* {
  for (final child in element.elements()) {
    if (_unread.contains(child.name)) continue;
    if (child.name == 'p') {
      yield child;
    } else {
      yield* _paragraphs(child);
    }
  }
}

List<RawChapter> _chapters(Iterable<MarkupElement> paragraphs, Set<String> headingStyles) {
  final chapters = <RawChapter>[];
  String? title;
  var text = <String>[];

  void endChapter() {
    // A titled chapter starts with the paragraph of its heading.
    chapters.add(RawChapter(title: title, paragraphs: text, headings: title == null ? 0 : 1));
    text = <String>[];
  }

  void add(MarkupElement paragraph) {
    final buffer = StringBuffer();
    // The paragraphs of text boxes, which stand inside this one, are read after it.
    final boxed = <MarkupElement>[];
    _write(paragraph, buffer, boxed);
    final line = '$buffer';
    if (line.trim().isNotEmpty) {
      final properties = paragraph.child('pPr');
      final style = properties?.child('pStyle')?.attributes['val']?.toLowerCase();
      if (headingStyles.contains(style) || _isTopOutline(properties)) {
        endChapter();
        title = line;
      }
      text.add(line);
    }
    boxed.forEach(add);
  }

  paragraphs.forEach(add);
  endChapter();
  return chapters;
}

void _write(MarkupElement element, StringBuffer buffer, List<MarkupElement> boxed) {
  for (final child in element.elements()) {
    switch (child.name) {
      case 't':
        buffer.write(child.text);
      case 'tab' || 'br' || 'cr':
        buffer.write(' ');
      case 'noBreakHyphen':
        buffer.write('-');
      case 'p':
        boxed.add(child);
      case final String name when !_unread.contains(name):
        _write(child, buffer, boxed);
      default:
        break;
    }
  }
}
