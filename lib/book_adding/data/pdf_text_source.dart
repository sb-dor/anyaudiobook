import 'dart:math' as math;

import 'package:book_reader/book_reader.dart';
import 'package:pdfrx/pdfrx.dart';

/// What a PDF file holds that a book is made of: the lines of its pages and its outline. pdfrx
/// gives no title or author of the document.
final class PdfContent {
  const PdfContent({required this.pages, required this.outline});

  final List<PdfPageLines> pages;
  final List<PdfOutlineEntry> outline;
}

/// The reading was called off by its caller.
final class PdfReadCancelled implements Exception {
  const PdfReadCancelled();

  @override
  String toString() => 'PdfReadCancelled';
}

/// Takes the text out of PDF files.
abstract interface class IPdfTextSource {
  /// Reads the PDF at [path]. [onPage] is told of each page read, counted from 1. [isCancelled]
  /// is asked before each page; once it says yes, reading ends with [PdfReadCancelled].
  ///
  /// Throws [BookProblemException] with [BookProblem.locked] for a document under a password, and
  /// with [BookProblem.damaged] for one that cannot be opened or read.
  Future<PdfContent> read(
    String path, {
    void Function(int page, int pages)? onPage,
    bool Function()? isCancelled,
  });
}

/// The error of PDFium for a kind of protection it does not know.
const int _securityError = 5;

/// How far an outline is followed down.
const int _outlineDepth = 8;

/// The least height a gap is measured by: a dash is a fraction of a point high.
const double _minHeight = 8;

/// The characters PDFium gives for a hyphen that cuts a word at a line end.
const Set<int> _lineHyphens = <int>{0x02, 0xFFFE};

/// [IPdfTextSource] with PDFium, through pdfrx. PDFium works in an isolate of pdfrx; what is done
/// here for a page is one pass over its characters.
final class PdfTextSource implements IPdfTextSource {
  const PdfTextSource();

  @override
  Future<PdfContent> read(
    String path, {
    void Function(int page, int pages)? onPage,
    bool Function()? isCancelled,
  }) async {
    await pdfrxFlutterInitialize();
    try {
      final document = await PdfDocument.openFile(path);
      try {
        final pages = <PdfPageLines>[];
        for (final (index, page) in document.pages.indexed) {
          if (isCancelled?.call() ?? false) throw const PdfReadCancelled();
          pages.add(
            PdfPageLines(width: page.width, height: page.height, lines: await _lines(page)),
          );
          onPage?.call(index + 1, document.pages.length);
        }
        return PdfContent(pages: pages, outline: _outline(await document.loadOutline()));
      } finally {
        await document.dispose();
      }
    } on PdfPasswordException catch (_, stackTrace) {
      Error.throwWithStackTrace(const BookProblemException(BookProblem.locked), stackTrace);
    } on PdfException catch (error, stackTrace) {
      // The message is not passed on: nothing of the file is to reach a log.
      final problem = error.errorCode == _securityError ? BookProblem.locked : BookProblem.damaged;
      Error.throwWithStackTrace(BookProblemException(problem), stackTrace);
    }
  }
}

/// The lines of [page]. A line ends where PDFium ends one, after a hyphen that cuts a word, and at
/// a gap wider than two heights of the text, as between columns.
Future<List<PdfLine>> _lines(PdfPage page) async {
  final raw = await page.loadText();
  if (raw == null) return const <PdfLine>[];

  final lines = <PdfLine>[];
  final text = StringBuffer();
  // The box of the line, in points from the top left of the page as it is shown.
  var left = 0.0;
  var top = 0.0;
  var right = 0.0;
  var bottom = 0.0;
  var boxed = false;

  void end() {
    final line = text.toString().trim();
    if (boxed && line.isNotEmpty) {
      lines.add(
        PdfLine(text: line, left: left, top: top, width: right - left, height: bottom - top),
      );
    }
    text.clear();
    boxed = false;
  }

  var index = 0;
  for (final rune in raw.fullText.runes) {
    final at = index++;
    if (rune == 0x0A || rune == 0x0D) {
      end();
    } else if (_lineHyphens.contains(rune)) {
      text.write('-');
      end();
    } else if (rune <= 0x20 || rune == 0xA0) {
      text.write(' ');
    } else {
      final rect = at < raw.charRects.length ? raw.charRects[at] : null;
      if (rect != null && rect.isNotEmpty) {
        final shown = rect.rotate(page.rotation.index, page);
        final glyphTop = page.height - shown.top;
        final glyphBottom = page.height - shown.bottom;
        if (boxed && shown.left - right > math.max(bottom - top, _minHeight) * 2) end();
        if (!boxed) {
          (left, top, right, bottom) = (shown.left, glyphTop, shown.right, glyphBottom);
          boxed = true;
        } else {
          if (shown.left < left) left = shown.left;
          if (glyphTop < top) top = glyphTop;
          if (shown.right > right) right = shown.right;
          if (glyphBottom > bottom) bottom = glyphBottom;
        }
      }
      text.writeCharCode(rune);
    }
  }
  end();
  return lines;
}

/// The outline of the document; the lines under one that points nowhere stand in its place.
List<PdfOutlineEntry> _outline(List<PdfOutlineNode> nodes, [int depth = 0]) {
  if (depth == _outlineDepth) return const <PdfOutlineEntry>[];
  return <PdfOutlineEntry>[
    for (final node in nodes)
      if (node.dest case final PdfDest dest)
        PdfOutlineEntry(
          title: node.title,
          page: dest.pageNumber - 1,
          entries: _outline(node.children, depth + 1),
        )
      else
        ..._outline(node.children, depth + 1),
  ];
}
