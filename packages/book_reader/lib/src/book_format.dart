import 'dart:typed_data';

import 'package:book_reader/src/book_problem.dart';
import 'package:book_reader/src/text_decoding.dart';
import 'package:book_reader/src/zip_book.dart';

/// The name of the stream that holds a document under a password, as OLE writes names.
final List<int> _encryptedPackage = <int>[
  for (final unit in 'EncryptedPackage'.codeUnits) ...<int>[unit, 0],
];

/// The kinds of book files the app reads.
enum BookFormat { epub, fb2, docx, txt, pdf }

/// How much of a file is looked at for the marks of a kind.
const int _sniffLength = 4096;

/// The kind of the book whose first bytes are [head], in a file with [extension] (with or without
/// its dot). The content decides; the extension only where the content cannot.
///
/// [head] may be a few kilobytes or the whole file. A zip is told apart most surely from the whole
/// file, whose directory is at its end.
///
/// A file with a known extension and unrecognised content is taken at its word, so that reading it
/// says it is damaged. Throws [BookProblemException] with [BookProblem.unknownKind] for anything
/// else.
BookFormat bookFormat(Uint8List head, String extension) {
  final suffix = extension.toLowerCase().replaceFirst('.', '');
  final sniffed = Uint8List.sublistView(
    head,
    0,
    head.length < _sniffLength ? head.length : _sniffLength,
  );
  final start = decodeByMark(sniffed) ?? String.fromCharCodes(sniffed);

  if (start.startsWith('%PDF-')) return BookFormat.pdf;
  // A Word file with a password is not the zip it holds, but an OLE file around it.
  final isOle = _startsWith(head, const <int>[0xD0, 0xCF, 0x11, 0xE0]);
  if (isOle && _contains(head, _encryptedPackage)) {
    throw const BookProblemException(BookProblem.locked);
  }
  // An old Word file, RTF and Kindle books are never text, whatever they are called.
  if (isOle ||
      start.startsWith(r'{\rtf') ||
      _isAt(head, 60, 'BOOKMOBI') ||
      _isAt(head, 60, 'TEXtREAd')) {
    throw const BookProblemException(BookProblem.unknownKind);
  }
  if (isZip(head)) {
    final format = _zipFormat(head);
    if (format != null) return format;
  }
  final markup = start.trimLeft();
  // The mark of UTF-8 reads as three characters when the bytes are taken one by one.
  if ((markup.startsWith('<') || markup.startsWith('\u00EF\u00BB\u00BF<')) &&
      markup.contains('<FictionBook')) {
    return BookFormat.fb2;
  }
  return switch (suffix) {
    // A file with no ending, or the one a phone gives to what it has no type for, may be text.
    'txt' || 'text' || '' || 'bin' when !_isBinary(sniffed) => BookFormat.txt,
    'epub' => BookFormat.epub,
    'fb2' => BookFormat.fb2,
    'docx' => BookFormat.docx,
    'pdf' => BookFormat.pdf,
    _ => throw const BookProblemException(BookProblem.unknownKind),
  };
}

BookFormat? _zipFormat(Uint8List head) {
  final names = zipNames(head);
  if (names.contains('META-INF/container.xml') || _isAt(head, 38, 'application/epub+zip')) {
    return BookFormat.epub;
  }
  if (names.contains('word/document.xml') ||
      (names.contains('[Content_Types].xml') && names.any((name) => name.startsWith('word/')))) {
    return BookFormat.docx;
  }
  if (names.where((name) => name.toLowerCase().endsWith('.fb2')).length == 1) return BookFormat.fb2;
  if (names.any((name) => name.toLowerCase().endsWith('.opf'))) return BookFormat.epub;
  return null;
}

bool _startsWith(Uint8List bytes, List<int> mark) {
  if (bytes.length < mark.length) return false;
  for (var i = 0; i < mark.length; i++) {
    if (bytes[i] != mark[i]) return false;
  }
  return true;
}

bool _contains(Uint8List bytes, List<int> mark) {
  for (
    var i = bytes.indexOf(mark.first);
    i >= 0 && i + mark.length <= bytes.length;
    i = bytes.indexOf(mark.first, i + 1)
  ) {
    var found = 1;
    while (found < mark.length && bytes[i + found] == mark[found]) {
      found++;
    }
    if (found == mark.length) return true;
  }
  return false;
}

bool _isAt(Uint8List bytes, int offset, String text) =>
    bytes.length >= offset + text.length &&
    String.fromCharCodes(bytes, offset, offset + text.length) == text;

/// Whether [bytes] hold more control characters than a text file has by accident.
bool _isBinary(Uint8List bytes) {
  if (decodeByMark(bytes) != null) return false;
  var controls = 0;
  for (final byte in bytes) {
    // Tab, the line ends, form feed and the old end-of-file mark are part of text.
    if (byte < 0x20 && byte != 9 && byte != 10 && byte != 12 && byte != 13 && byte != 0x1A) {
      controls++;
    }
  }
  return controls * 50 > bytes.length;
}
