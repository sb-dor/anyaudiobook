import 'dart:typed_data';

import 'package:book_reader/src/block_text.dart';
import 'package:book_reader/src/book_problem.dart';
import 'package:book_reader/src/html_page.dart';
import 'package:book_reader/src/markup.dart';
import 'package:book_reader/src/raw_book.dart';
import 'package:book_reader/src/text_decoding.dart';
import 'package:book_reader/src/zip_book.dart';

/// A part of the table of contents with more text than this, about an hour and a half of
/// listening, is read by the chapters listed under it.
const int _longPart = 80000;

/// The ways fonts are scrambled so that they are of no use outside their book. Not copy
/// protection.
const Set<String> _fontScrambling = <String>{
  'http://www.idpf.org/2008/embedding',
  'http://ns.adobe.com/pdf/enc#RC',
};

final RegExp _fontFile = RegExp(r'\.(ttf|otf|ttc|woff2?)$', caseSensitive: false);
final RegExp _pageFile = RegExp(r'\.x?html?$', caseSensitive: false);
final RegExp _spaces = RegExp(r'\s+');
final RegExp _footnoteKind = RegExp('noteref|footnote|endnote|rearnote');

/// A line of the table of contents: what it is called and where it points.
final class _Entry {
  const _Entry(this.title, this.page, this.anchor, this.entries);

  final String title;

  /// The entry of the zip, `null` when the line points nowhere.
  final String? page;
  final String? anchor;
  final List<_Entry> entries;
}

/// Reads an EPUB 2 or 3.
///
/// Chapters are the top level of the table of contents. A level with a single line is a wrapper
/// around the book, and a very long part is read by its chapters: the lines below them then count
/// too. Without a table, each page of the reading order is a chapter.
RawBook readEpub(Uint8List bytes) {
  final zip = ZipBook.open(bytes);
  _checkEncryption(zip);

  final package = _Package.read(zip);
  final entries = package.tableOfContents();

  final anchors = <String, Set<String>>{};
  void wanted(List<_Entry> entries) {
    for (final entry in entries) {
      if (entry case _Entry(:final page?, :final anchor?)) {
        (anchors[page] ??= <String>{}).add(anchor);
      }
      wanted(entry.entries);
    }
  }

  wanted(entries);

  // Every page in one run of paragraphs, with the places the table may point at.
  final paragraphs = <String>[];
  final headings = <int>{};
  final places = <String, int>{};
  final pages = <({String? heading, int start, int end})>[];
  for (final page in package.pages(listed: _pagesOf(entries).toSet())) {
    final root = parsePage(decodeXml(zip.read(page)!));
    final text = BlockText(skip: _skip, anchorsWanted: anchors[page] ?? const <String>{})
      ..add(root);
    final start = paragraphs.length;
    places[page] = start;
    for (final MapEntry(:key, :value) in text.anchors.entries) {
      places['$page#$key'] = start + value;
    }
    paragraphs.addAll(text.paragraphs);
    headings.addAll(<int>[for (final index in text.headings) start + index]);
    pages.add((heading: _heading(root), start: start, end: paragraphs.length));
  }

  RawChapter chapter(String? title, int start, int end) => RawChapter(
    title: title,
    paragraphs: paragraphs.sublist(start, end),
    headings: leadingHeadings(headings, start, end),
  );

  final cuts = _cuts(entries, paragraphs, places);
  return RawBook(
    title: package.title,
    author: package.author,
    language: package.language,
    chapters: <RawChapter>[
      if (cuts.isEmpty)
        for (final (:heading, :start, :end) in pages) chapter(heading, start, end)
      else ...<RawChapter>[
        if (cuts.first.$1 > 0) chapter(null, 0, cuts.first.$1),
        for (final (index, (start, title)) in cuts.indexed)
          chapter(title, start, index + 1 < cuts.length ? cuts[index + 1].$1 : paragraphs.length),
      ],
    ],
  );
}

/// The pages the lines of a table of contents point at.
Iterable<String> _pagesOf(List<_Entry> entries) sync* {
  for (final entry in entries) {
    if (entry.page case final String page) yield page;
    yield* _pagesOf(entry.entries);
  }
}

/// Throws [BookProblem.locked] when anything but fonts is encrypted.
void _checkEncryption(ZipBook zip) {
  final name = zip.find('META-INF/encryption.xml');
  if (name == null) return;
  for (final data in parseXml(decodeXml(zip.read(name)!)).descendants('EncryptedData')) {
    final algorithm = data.child('EncryptionMethod')?.attributes['Algorithm'];
    final uri = data.descendants('CipherReference').firstOrNull?.attributes['URI'] ?? '';
    if (!_fontScrambling.contains(algorithm) && !_fontFile.hasMatch(uri)) {
      throw const BookProblemException(BookProblem.locked);
    }
  }
}

/// A file the package lists.
typedef _Item = ({String href, String type, Set<String> properties});

/// The package document: what the book is and which files are read in which order.
final class _Package {
  _Package._(this._zip, this._path, this._root, this._items);

  factory _Package.read(ZipBook zip) {
    final path = _packagePath(zip);
    final root = parseXml(decodeXml(zip.read(path)!));
    final items = <String, _Item>{
      for (final item
          in root.child('manifest')?.elements('item') ?? const Iterable<MarkupElement>.empty())
        if (item.attributes case {'id': final id, 'href': final href})
          id: (
            href: href,
            type: item.attributes['media-type'] ?? '',
            properties: (item.attributes['properties'] ?? '').split(_spaces).toSet(),
          ),
    };
    return _Package._(zip, path, root, items);
  }

  static String _packagePath(ZipBook zip) {
    final container = zip.find('META-INF/container.xml');
    if (container != null) {
      for (final file in parseXml(decodeXml(zip.read(container)!)).descendants('rootfile')) {
        final path = zip.find(file.attributes['full-path'] ?? '');
        if (path != null) return path;
      }
    }
    return zip.names.where((name) => name.toLowerCase().endsWith('.opf')).firstOrNull ??
        (throw const BookProblemException(BookProblem.damaged));
  }

  final ZipBook _zip;
  final String _path;
  final MarkupElement _root;
  final Map<String, _Item> _items;

  String? _metadata(String name) => _root
      .child('metadata')
      ?.descendants(name)
      .map((element) => element.text.trim())
      .where((text) => text.isNotEmpty)
      .firstOrNull;

  String? get title => _metadata('title');

  String? get author => _metadata('creator');

  String? get language => _metadata('language');

  /// The pages of the reading order. A page aside from it (`linear="no"`) is left out unless it
  /// is [listed] in the table of contents or the whole book is marked so.
  List<String> pages({required Set<String> listed}) {
    final all = <(String, bool)>[
      for (final reference
          in _root.child('spine')?.elements('itemref') ?? const Iterable<MarkupElement>.empty())
        if (_items[reference.attributes['idref']] case final item?
            when item.type.contains('html') || _pageFile.hasMatch(item.href))
          if (_zip.find(item.href, from: _path) case final String page)
            (page, reference.attributes['linear'] != 'no'),
    ];
    final anyLinear = all.any((page) => page.$2);
    final result = <String>{
      for (final (page, isLinear) in all)
        if (isLinear || !anyLinear || listed.contains(page)) page,
    };
    if (result.isEmpty) throw const BookProblemException(BookProblem.damaged);
    return result.toList();
  }

  /// From the EPUB 3 navigation page, else from the EPUB 2 NCX; empty with neither. A table that
  /// cannot be read is gone without: the book itself may be whole.
  List<_Entry> tableOfContents() {
    final sources = <(bool Function(_Item item), List<_Entry> Function(String path))>[
      ((item) => item.properties.contains('nav'), _navEntries),
      ((item) => item.type == 'application/x-dtbncx+xml', _ncxEntries),
    ];
    for (final (isTable, read) in sources) {
      for (final item in _items.values.where(isTable)) {
        final path = _zip.find(item.href, from: _path);
        if (path == null) continue;
        try {
          final entries = read(path);
          if (entries.isNotEmpty) return entries;
        } on Exception {
          continue;
        }
      }
    }
    return const <_Entry>[];
  }

  List<_Entry> _navEntries(String path) {
    final navs = parsePage(decodeXml(_zip.read(path)!)).descendants('nav').toList();
    final nav =
        navs.where((nav) => nav.attributes['type']?.contains('toc') ?? false).firstOrNull ??
        navs.firstOrNull;
    final list = nav?.descendants('ol').firstOrNull;
    return list == null ? const <_Entry>[] : _listEntries(list, path);
  }

  List<_Entry> _ncxEntries(String path) {
    final map = parseXml(decodeXml(_zip.read(path)!)).child('navMap');
    return map == null ? const <_Entry>[] : _pointEntries(map, path);
  }

  _Entry _entry(String title, String? href, String from, List<_Entry> entries) {
    if (href == null) return _Entry(title, null, null, entries);
    final hash = href.indexOf('#');
    return _Entry(
      title,
      hash == 0 ? from : _zip.find(href, from: from),
      hash < 0 ? null : href.substring(hash + 1),
      entries,
    );
  }

  List<_Entry> _listEntries(MarkupElement list, String from) => <_Entry>[
    for (final line in list.elements('li')) _listEntry(line, from),
  ];

  _Entry _listEntry(MarkupElement line, String from) {
    final nested = line.child('ol');
    // The link may be wrapped, but never in the list of the lines below.
    final link = <MarkupElement>[
      for (final child in line.elements())
        if (child.name == 'a') child else if (child.name != 'ol') ...child.descendants('a'),
    ].firstOrNull;
    return _entry(
      link == null ? '' : joinTitle(titleLines(link, skip: _skip)),
      link?.attributes['href'],
      from,
      nested == null ? const <_Entry>[] : _listEntries(nested, from),
    );
  }

  List<_Entry> _pointEntries(MarkupElement parent, String from) => <_Entry>[
    for (final point in parent.elements('navPoint'))
      _entry(
        point.child('navLabel')?.text.trim() ?? '',
        point.child('content')?.attributes['src'],
        from,
        _pointEntries(point, from),
      ),
  ];
}

/// Where the table of contents cuts [paragraphs] into chapters, and their titles; empty when it
/// points nowhere.
List<(int, String)> _cuts(List<_Entry> entries, List<String> paragraphs, Map<String, int> places) {
  // An anchor that is not there leads to the top of its page.
  int? place(_Entry entry) => places['${entry.page}#${entry.anchor}'] ?? places[entry.page];

  // A line that points nowhere gives way to those below it.
  List<(_Entry, int)> placed(List<_Entry> entries) => <(_Entry, int)>[
    for (final entry in entries)
      if (place(entry) case final int start) (entry, start) else ...placed(entry.entries),
  ];

  // The length of the text before each paragraph.
  final before = <int>[0];
  for (final paragraph in paragraphs) {
    before.add(before.last + paragraph.length);
  }

  final starts = <(int, int, String)>[];
  void choose(List<_Entry> entries, int end) {
    final level = placed(entries);
    for (final (index, (entry, start)) in level.indexed) {
      starts.add((start, starts.length, entry.title));
      if (entry.entries.isEmpty) continue;
      final next = index + 1 < level.length ? level[index + 1].$2 : end;
      if (level.length == 1 || before[next] - before[start] > _longPart) {
        choose(entry.entries, next);
      }
    }
  }

  choose(entries, paragraphs.length);
  // In the order of the book; of two lines for one place, the one listed first.
  starts.sort((a, b) => a.$1 != b.$1 ? a.$1.compareTo(b.$1) : a.$2.compareTo(b.$2));
  return <(int, String)>[
    for (final (index, (start, _, title)) in starts.indexed)
      if (index == 0 || starts[index - 1].$1 != start) (start, title),
  ];
}

/// The first heading of a page.
String? _heading(MarkupElement element) {
  if (_skip(element)) return null;
  if (element.name case 'h1' || 'h2' || 'h3') {
    return joinTitle(titleLines(element, skip: _skip));
  }
  for (final child in element.elements()) {
    if (_heading(child) case final String heading) return heading;
  }
  return null;
}

/// What a page holds besides its text: code, pictures, the table of contents, ruby, footnotes, and
/// what it hides, also "until-found".
bool _skip(MarkupElement element) =>
    element.attributes.containsKey('hidden') ||
    switch (element.name) {
      'head' || 'script' || 'style' || 'svg' || 'math' || 'noscript' || 'template' => true,
      'iframe' || 'nav' || 'rt' || 'rp' => true,
      'a' ||
      'aside' ||
      'div' ||
      'section' => _footnoteKind.hasMatch(element.attributes['type'] ?? ''),
      _ => false,
    };
