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

/// Reads an FB2 file, plain or in a zip.
RawBook readFb2(Uint8List bytes) {
  // HTML knows these names, and would not take them as FB2 means them.
  final page = parsePage(
    decodeXml(isZip(bytes) ? _unzip(bytes) : bytes),
    ownNames: const <String>{'body', 'style', 'title'},
  );
  final root = page.name == 'fictionbook' ? page : page.descendants('fictionbook').firstOrNull;
  if (root == null) throw const BookProblemException(BookProblem.damaged);

  final info = root.child('description')?.child('title-info');
  return RawBook(
    title: info?.child('book-title')?.text,
    author: _author(info?.child('author')),
    language: info?.child('lang')?.text,
    chapters: _chapters(<MarkupElement>[
      for (final body in root.elements('body'))
        if (!_noteBodies.contains(body.attributes['name']?.toLowerCase())) body,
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
/// What stands before the first section is a chapter too, and what stands after a section is
/// part of its chapter: all is read in the order of the file.
List<RawChapter> _chapters(List<MarkupElement> bodies) {
  final sections = <MarkupElement>[for (final body in bodies) ...body.elements('section')];
  final wrapper = switch (sections) {
    [final only] when only.elements('section').length > 1 => only,
    _ => null,
  };

  // The title element and the text of each chapter; the first is what opens the book.
  final chapters = <(MarkupElement?, BlockText)>[(null, BlockText(skip: _skip))];
  void walk(MarkupElement container) {
    for (final child in container.children) {
      switch (child) {
        case MarkupText():
          chapters.last.$2.add(MarkupElement('p')..children.add(child));
        case MarkupElement(name: 'section') when identical(child, wrapper):
          walk(child);
        case MarkupElement(name: 'section'):
          chapters.add((child.child('title'), BlockText(skip: _skip)..add(child)));
        case MarkupElement():
          chapters.last.$2.add(child);
          if (child.name == 'title' && chapters.length == 1 && chapters.first.$1 == null) {
            chapters.first = (child, chapters.first.$2);
          }
      }
    }
  }

  bodies.forEach(walk);
  return <RawChapter>[
    for (final (title, text) in chapters)
      RawChapter(
        title: title == null ? null : joinTitle(titleLines(title, skip: _skip)),
        paragraphs: text.paragraphs,
        headings: leadingHeadings(text.headings, 0, text.paragraphs.length),
      ),
  ];
}

/// Pictures, and the marks that point to footnotes.
bool _skip(MarkupElement element) =>
    element.name == 'binary' || (element.name == 'a' && element.attributes['type'] == 'note');
