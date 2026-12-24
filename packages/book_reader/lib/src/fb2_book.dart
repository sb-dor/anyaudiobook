import 'dart:typed_data';

import 'package:book_reader/src/block_text.dart';
import 'package:book_reader/src/book_problem.dart';
import 'package:book_reader/src/html_page.dart';
import 'package:book_reader/src/markup.dart';
import 'package:book_reader/src/raw_book.dart';
import 'package:book_reader/src/text_decoding.dart';
import 'package:book_reader/src/zip_book.dart';

/// The bodies that hold footnotes and comments, not the book.
const Set<String> _noteBodies = <String>{'notes', 'comments', 'footnotes'};

/// What a file too broken for HTML keeps of its structure: the book, its data, its chapters, and
/// what is not to be read.
const Set<String> _structure = <String>{
  'fictionbook', 'description', 'title-info', 'book-title', 'author', 'first-name', //
  'middle-name', 'last-name', 'nickname', 'lang', 'body', 'section', 'title', 'binary',
};

/// Reads an FB2 file, plain or in a zip.
RawBook readFb2(Uint8List bytes) {
  // HTML knows these names, and would not take them as FB2 means them.
  final page = parsePage(
    decodeXml(isZip(bytes) ? _unzip(bytes) : bytes),
    ownNames: const <String>{'body', 'style', 'title'},
    kept: _structure,
  );
  final root = page.name == 'fictionbook' ? page : page.descendants('fictionbook').firstOrNull;
  if (root == null) throw const BookProblemException(BookProblem.damaged);

  final info = root.child('description')?.child('title-info');
  final title = info?.child('book-title')?.text;
  final author = info?.child('author');
  final (content, bodyTitles) = _content(page, root);
  return RawBook(
    title: title,
    author: _author(author),
    language: info?.child('lang')?.text,
    chapters: _chapters(
      content,
      bodyTitles,
      // The words of the book's name and of its author's.
      _wordsOf(<String?>[
        title,
        for (final part in author?.children ?? const <MarkupNode>[])
          if (part is MarkupElement) part.text,
      ]),
    ),
  );
}

final RegExp _word = RegExp(r'[\p{L}\p{N}]+', unicode: true);

Set<String> _wordsOf(Iterable<String?> texts) => <String>{
  for (final text in texts.nonNulls)
    for (final match in _word.allMatches(text.toLowerCase())) match[0]!,
};

/// What a book holds besides its bodies.
const Set<String> _notText = <String>{'description', 'binary', 'stylesheet'};

/// All that the bodies of the book [root] hold, notes aside, in the order of the file. In a file
/// that is not well formed a stray end tag closes a body, or the book itself, early: what then
/// stands outside, in the [page], still belongs. With it, which of the nodes are titles of bodies.
(List<MarkupNode>, Set<MarkupNode>) _content(MarkupElement page, MarkupElement root) {
  final beside = page.child('body')?.children ?? const <MarkupNode>[];
  final outer = <MarkupNode>[
    if (beside.contains(root))
      for (final node in beside)
        if (node == root) ...root.children else node
    else
      ...root.children,
  ];
  final bodyTitles = <MarkupNode>{
    for (final node in outer)
      if (node case MarkupElement(name: 'body')) ...node.elements('title'),
  };
  final content = <MarkupNode>[
    for (final node in outer)
      if (node case MarkupElement(name: 'body'))
        if (_noteBodies.contains(node.attributes['name']?.toLowerCase()))
          ...const <MarkupNode>[]
        else
          ...node.children
      else if (node case MarkupElement(:final name) when !_notText.contains(name))
        node
      else if (node case MarkupText(:final text) when text.trim().isNotEmpty)
        node,
  ];
  return (content, bodyTitles);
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

/// A chapter for each top section; with one section around them all, for that one and each
/// section in it. What stands before the first section is a chapter too, and what stands after a
/// section is part of its chapter: all is read in the order of the file.
///
/// The title of a body that says no more than [bookWords], the name of the book and its author,
/// is left out. Any other opens the next chapter that has text.
List<RawChapter> _chapters(
  List<MarkupNode> content,
  Set<MarkupNode> bodyTitles,
  Set<String> bookWords,
) {
  final sections = <MarkupElement>[
    for (final node in content)
      if (node case MarkupElement(name: 'section')) node,
  ];
  final wrapper = switch (sections) {
    [final only] when only.elements('section').length > 1 => only,
    _ => null,
  };

  // The title element and the text of each chapter, and the body titles that wait before it.
  final chapters = <({MarkupElement? title, BlockText text, List<MarkupElement> before})>[];
  var waiting = <MarkupElement>[];
  void start(MarkupElement? title) {
    chapters.add((title: title, text: BlockText(skip: _skip), before: waiting));
    waiting = <MarkupElement>[];
  }

  void walk(List<MarkupNode> nodes) {
    for (final child in nodes) {
      switch (child) {
        case MarkupElement() when bodyTitles.contains(child):
          final words = _wordsOf(titleLines(child, skip: _skip));
          if (!bookWords.containsAll(words)) waiting.add(child);
        case MarkupElement(name: 'section') when identical(child, wrapper):
          start(child.child('title'));
          walk(child.children);
        case MarkupElement(name: 'section'):
          start(child.child('title'));
          chapters.last.text.add(child);
        case MarkupText() || MarkupElement():
          if (chapters.isEmpty || waiting.isNotEmpty) start(null);
          chapters.last.text.add(
            child is MarkupElement ? child : (MarkupElement('p')..children.add(child)),
          );
      }
    }
  }

  walk(content);
  if (waiting.isNotEmpty) start(null);

  final openings = <String>[];
  final result = <RawChapter>[];
  for (final (:title, :text, :before) in chapters) {
    openings.addAll(<String>[for (final element in before) ...titleLines(element, skip: _skip)]);
    final heading = title == null ? const <String>[] : titleLines(title, skip: _skip);
    final hasText = text.paragraphs.length > heading.length;
    final opening = hasText ? <String>[...openings] : const <String>[];
    if (hasText) openings.clear();
    result.add(
      RawChapter(
        title: title == null ? null : joinTitle(heading),
        // The opening goes after the title's lines, so that they are still found at the start.
        paragraphs: <String>[
          ...text.paragraphs.take(heading.length),
          ...opening,
          ...text.paragraphs.skip(heading.length),
        ],
        headings: opening.isEmpty
            ? leadingHeadings(text.headings, 0, text.paragraphs.length)
            : heading.length,
      ),
    );
  }
  // Body titles with no text after them are read in their place, as a title and no text.
  if (openings.isNotEmpty) {
    result.add(
      RawChapter(title: joinTitle(openings), paragraphs: openings, headings: openings.length),
    );
  }
  return result;
}

/// Pictures, and the marks that point to footnotes.
bool _skip(MarkupElement element) =>
    element.name == 'binary' || (element.name == 'a' && element.attributes['type'] == 'note');
