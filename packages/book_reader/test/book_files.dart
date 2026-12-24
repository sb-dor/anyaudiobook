// Markup is joined without spaces.
// ignore_for_file: missing_whitespace_between_adjacent_strings

import 'dart:convert';
import 'dart:typed_data';

import 'package:archive/archive.dart';
import 'package:book_reader/book_reader.dart';
import 'package:enough_convert/windows.dart';
import 'package:flutter_test/flutter_test.dart';

/// Book files built in memory for the tests.
Uint8List utf8Bytes(String text) => utf8.encode(text);

Uint8List cp1251(String text) => Uint8List.fromList(const Windows1251Codec().encode(text));

Uint8List utf16(String text, {Endian endian = Endian.little, bool mark = true}) {
  final units = <int>[if (mark) 0xFEFF, ...text.codeUnits];
  final data = ByteData(units.length * 2);
  for (var i = 0; i < units.length; i++) {
    data.setUint16(i * 2, units[i], endian);
  }
  return data.buffer.asUint8List();
}

/// A zip of [entries]: each a `String`, written as UTF-8, or bytes. `mimetype` is stored as it is.
Uint8List zip(Map<String, Object> entries) {
  final archive = Archive();
  for (final MapEntry(key: name, value: content) in entries.entries) {
    final file = ArchiveFile.bytes(name, switch (content) {
      final String text => utf8Bytes(text),
      final List<int> bytes => bytes,
      _ => throw ArgumentError.value(content, name),
    });
    if (name == 'mimetype') file.compression = CompressionType.none;
    archive.addFile(file);
  }
  return ZipEncoder().encodeBytes(archive);
}

/// An XHTML document with [body] inside.
String xhtml(String body, {String head = ''}) =>
    '<?xml version="1.0" encoding="utf-8"?>'
    '<!DOCTYPE html>'
    '<html xmlns="http://www.w3.org/1999/xhtml" xmlns:epub="http://www.idpf.org/2007/ops">'
    '<head><title>Ignored</title>$head</head><body>$body</body></html>';

/// The `META-INF/container.xml` that points at [opf].
String container([String opf = 'content.opf']) =>
    '<?xml version="1.0"?><container version="1.0" '
    'xmlns="urn:oasis:names:tc:opendocument:xmlns:container"><rootfiles>'
    '<rootfile full-path="$opf" media-type="application/oebps-package+xml"/>'
    '</rootfiles></container>';

/// A package document. [items] maps an id to its href; [spine] lists ids, `id?` for one that is
/// not linear.
String opf({
  required Map<String, String> items,
  required List<String> spine,
  String title = 'The Book',
  String author = 'Jane Doe',
  String language = 'en',
  String? nav,
  String? ncx,
}) {
  final manifest = StringBuffer();
  for (final MapEntry(key: id, value: href) in items.entries) {
    manifest.write('<item id="$id" href="$href" media-type="application/xhtml+xml"/>');
  }
  if (nav != null) {
    manifest.write(
      '<item id="nav" href="$nav" media-type="application/xhtml+xml" properties="nav"/>',
    );
  }
  if (ncx != null) {
    manifest.write('<item id="ncx" href="$ncx" media-type="application/x-dtbncx+xml"/>');
  }
  final order = StringBuffer();
  for (final id in spine) {
    order.write(
      id.endsWith('?')
          ? '<itemref idref="${id.substring(0, id.length - 1)}" linear="no"/>'
          : '<itemref idref="$id"/>',
    );
  }
  return '<?xml version="1.0"?><package xmlns="http://www.idpf.org/2007/opf" version="3.0">'
      '<metadata xmlns:dc="http://purl.org/dc/elements/1.1/">'
      '<dc:title>$title</dc:title><dc:creator>$author</dc:creator>'
      '<dc:language>$language</dc:language></metadata>'
      '<manifest>$manifest</manifest>'
      '<spine${ncx == null ? '' : ' toc="ncx"'}>$order</spine></package>';
}

/// An EPUB 3 table of contents whose `<ol>` holds [list].
String nav(String list) => xhtml('<nav epub:type="toc"><h1>Contents</h1><ol>$list</ol></nav>');

String navItem(String href, String label, [String children = '']) =>
    '<li><a href="$href">$label</a>${children.isEmpty ? '' : '<ol>$children</ol>'}</li>';

/// An EPUB with `content.opf` at the root; [extra] adds or replaces entries.
Uint8List epub({
  required Map<String, String> documents,
  List<String>? spine,
  Map<String, Object> extra = const <String, Object>{},
  String? toc,
  String? ncx,
  String title = 'The Book',
  String language = 'en',
}) {
  final items = <String, String>{
    for (var i = 0; i < documents.length; i++) 'c$i': documents.keys.elementAt(i),
  };
  return zip(<String, Object>{
    'mimetype': 'application/epub+zip',
    'META-INF/container.xml': container(),
    'content.opf': opf(
      items: items,
      spine: spine ?? items.keys.toList(),
      title: title,
      language: language,
      nav: toc == null ? null : 'nav.xhtml',
      ncx: ncx == null ? null : 'toc.ncx',
    ),
    'nav.xhtml': ?toc,
    'toc.ncx': ?ncx,
    ...documents,
    ...extra,
  });
}

/// An FB2 document: [body] is what the main `<body>` holds.
String fb2(
  String body, {
  String title = 'Степь',
  String language = 'ru',
  String encoding = 'utf-8',
  String notes = '',
}) =>
    '<?xml version="1.0" encoding="$encoding"?>'
    '<FictionBook xmlns="http://www.gribuser.ru/xml/fictionbook/2.0" '
    'xmlns:l="http://www.w3.org/1999/xlink">'
    '<description><title-info><genre>prose</genre>'
    '<author><first-name>Антон</first-name><last-name>Чехов</last-name></author>'
    '<book-title>$title</book-title><lang>$language</lang></title-info></description>'
    '<body>$body</body>$notes</FictionBook>';

/// A DOCX whose `<w:body>` holds [body]; [styles] maps a style id to its name.
Uint8List docx(
  String body, {
  Map<String, String> styles = const <String, String>{'Heading1': 'heading 1'},
  String? title,
  String language = 'en-US',
}) {
  const w = 'xmlns:w="http://schemas.openxmlformats.org/wordprocessingml/2006/main"';
  final styleList = StringBuffer();
  for (final MapEntry(key: id, value: name) in styles.entries) {
    styleList.write(
      '<w:style w:type="paragraph" w:styleId="$id"><w:name w:val="$name"/></w:style>',
    );
  }
  return zip(<String, Object>{
    '[Content_Types].xml': '<?xml version="1.0"?><Types/>',
    'word/document.xml': '<?xml version="1.0"?><w:document $w><w:body>$body</w:body></w:document>',
    'word/styles.xml': '<?xml version="1.0"?><w:styles $w>$styleList</w:styles>',
    'docProps/core.xml':
        '<?xml version="1.0"?><cp:coreProperties xmlns:cp="urn:cp" '
        'xmlns:dc="http://purl.org/dc/elements/1.1/">'
        '${title == null ? '' : '<dc:title>$title</dc:title>'}'
        '<dc:language>$language</dc:language></cp:coreProperties>',
  });
}

/// A DOCX paragraph of [text], in the style [style].
String paragraph(String text, {String? style}) =>
    '<w:p>${style == null ? '' : '<w:pPr><w:pStyle w:val="$style"/></w:pPr>'}'
    '<w:r><w:t xml:space="preserve">$text</w:t></w:r></w:p>';

/// The chapter titles of [book].
List<String> titles(BookText book) => <String>[for (final chapter in book.chapters) chapter.title];

/// The sentences of [chapter], whatever paragraph they are in.
List<String> sentencesOf(ChapterText chapter) => <String>[
  for (final paragraph in chapter.paragraphs) ...paragraph,
];

/// Matches the [BookProblemException] for [problem].
Matcher throwsProblem(BookProblem problem) =>
    throwsA(isA<BookProblemException>().having((error) => error.problem, 'problem', problem));
