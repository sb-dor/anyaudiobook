import 'dart:typed_data';

import 'package:book_reader/src/block_text.dart';
import 'package:book_reader/src/book_problem.dart';
import 'package:book_reader/src/markup.dart';
import 'package:book_reader/src/raw_book.dart';
import 'package:book_reader/src/text_decoding.dart';
import 'package:book_reader/src/zip_book.dart';

/// The bodies that hold footnotes and comments, not the book.
const Set<String> _noteBodies = <String>{'notes', 'comments', 'footnotes'};

/// Titles end a line each; joined into one they need a full stop unless one is there.
final RegExp _endsWithMark = RegExp(r'[.!?…:;,—–-]$');

/// Reads an FB2 file, plain or in a zip.
RawBook readFb2(Uint8List bytes) {
  final root = parseXml(decodeXml(isZip(bytes) ? _unzip(bytes) : bytes));
  if (root.name != 'FictionBook') throw const BookProblemException(BookProblem.damaged);

  final info = root.child('description')?.child('title-info');
  return RawBook(
    title: info?.child('book-title')?.text,
    author: _author(info?.child('author')),
    language: info?.child('lang')?.text,
    chapters: _chapters(<MarkupElement>[
      for (final body in root.elements('body'))
        if (!_noteBodies.contains(body.attributes['name'])) body,
    ]),
  );
}

Uint8List _unzip(Uint8List bytes) {
  final zip = ZipBook.open(bytes);
  final name = zip.names.where((name) => name.toLowerCase().endsWith('.fb2')).firstOrNull;
  final content = name == null ? null : zip.read(name);
  if (content == null) throw const BookProblemException(BookProblem.damaged);
  return content;
}

String? _author(MarkupElement? author) {
  if (author == null) return null;
  final name = <String>[
    for (final part in const <String>['first-name', 'middle-name', 'last-name'])
      if (author.child(part)?.text.trim() case final String text when text.isNotEmpty) text,
  ].join(' ');
  return name.isEmpty ? author.child('nickname')?.text : name;
}

/// A chapter for each top section; with one section around them all, for each section in it.
/// What a body says before its sections, epigraphs say, opens the chapter that follows.
List<RawChapter> _chapters(List<MarkupElement> bodies) {
  var sections = <MarkupElement>[for (final body in bodies) ...body.elements('section')];
  if (sections.isEmpty) {
    return <RawChapter>[
      RawChapter(paragraphs: <String>[for (final body in bodies) ..._opening(body)]),
    ];
  }
  final opening = <String>[for (final body in bodies) ..._opening(body)];
  if (sections case [final only] when only.elements('section').length > 1) {
    opening.addAll(_opening(only));
    sections = only.elements('section').toList();
  }
  return <RawChapter>[
    for (final (index, section) in sections.indexed)
      _chapter(section, index == 0 ? opening : const <String>[]),
  ];
}

/// The text of a body or section that is in none of its sections and is not its title.
List<String> _opening(MarkupElement element) {
  final text = BlockText(skip: _skip);
  for (final child in element.elements()) {
    if (child.name != 'title' && child.name != 'section') text.add(child);
  }
  return text.paragraphs;
}

RawChapter _chapter(MarkupElement section, List<String> opening) {
  final heading = switch (section.child('title')) {
    final MarkupElement title => paragraphsOf(title, skip: _skip),
    null => const <String>[],
  };
  final title = StringBuffer();
  var previous = '';
  for (final line in heading) {
    if (title.isNotEmpty) title.write(_endsWithMark.hasMatch(previous) ? ' ' : '. ');
    title.write(previous = line.trim());
  }
  // The opening goes after the title, so that the title is still found at the start.
  final paragraphs = paragraphsOf(section, skip: _skip)..insertAll(heading.length, opening);
  return RawChapter(title: title.isEmpty ? null : '$title', paragraphs: paragraphs);
}

/// Pictures, and the marks that point to footnotes.
bool _skip(MarkupElement element) =>
    element.name == 'binary' || (element.name == 'a' && element.attributes['type'] == 'note');
