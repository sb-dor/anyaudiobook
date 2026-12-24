import 'dart:typed_data';

import 'package:book_reader/src/book_format.dart';
import 'package:book_reader/src/book_problem.dart';
import 'package:book_reader/src/book_text.dart';
import 'package:book_reader/src/docx_book.dart';
import 'package:book_reader/src/epub_book.dart';
import 'package:book_reader/src/fb2_book.dart';
import 'package:book_reader/src/raw_book.dart';
import 'package:book_reader/src/txt_book.dart';
import 'package:xml/xml.dart';

/// Reads the book in [bytes], a file called [fileName] of the kind [format]: any kind but PDF.
///
/// The file is not trusted: whatever is wrong with it leaves as a [BookProblemException], which
/// holds nothing of the book. It takes as long as the book is large, so an app calls it in an
/// isolate.
BookText readBook(Uint8List bytes, BookFormat format, {required String fileName}) {
  try {
    final raw = switch (format) {
      BookFormat.txt => readTxt(bytes),
      BookFormat.fb2 => readFb2(bytes),
      BookFormat.epub => readEpub(bytes),
      BookFormat.docx => readDocx(bytes),
      BookFormat.pdf => throw ArgumentError.value(format, 'format', 'PDF is not read here'),
    };
    return bookText(raw, fileName: fileName);
  } on XmlException catch (_, stackTrace) {
    // The message of the parser quotes the file, so it goes no further.
    Error.throwWithStackTrace(const BookProblemException(BookProblem.damaged), stackTrace);
  } on FormatException catch (_, stackTrace) {
    Error.throwWithStackTrace(const BookProblemException(BookProblem.damaged), stackTrace);
  }
}
