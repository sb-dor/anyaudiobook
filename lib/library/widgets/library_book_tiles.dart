import 'dart:math' as math;

import 'package:anyaudiobook/_core/localization/localization.dart';
import 'package:anyaudiobook/library/models/library_book.dart';
import 'package:anyaudiobook/library/widgets/book_menu.dart';
import 'package:anyaudiobook/library/widgets/book_status.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ui/ui.dart' show AppColorsContext, BookCover;

/// A book in a list: its cover, title, author and how far it is.
class LibraryBookRow extends StatelessWidget {
  const LibraryBookRow({required this.book, required this.onTap, super.key});

  final LibraryBook book;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final muted = context.colors.muted;
    return BookMenu(
      book: book,
      builder: (context, actions) => MergeSemantics(
        child: Semantics(
          button: true,
          customSemanticsActions: actions,
          child: InkWell(
            onTap: onTap,
            borderRadius: BorderRadius.circular(8),
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 10),
              child: Row(
                spacing: 14,
                children: <Widget>[
                  SizedBox(
                    width: 48,
                    height: 72,
                    child: BookCover(
                      title: book.title,
                      colorIndex: book.colorIndex,
                      progress: book.progress,
                    ),
                  ),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      spacing: 2,
                      children: <Widget>[
                        Text(
                          book.title,
                          maxLines: 3,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
                        ),
                        if (book.author case final String author)
                          Text(
                            author,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(fontSize: 14, color: muted),
                          ),
                        Text(
                          bookStatus(Localization.of(context), book),
                          style: TextStyle(fontSize: 13, color: muted),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

const double _columnGap = 24;
const double _textGap = 10;
const double _lineHeight = 1.4;
const double _authorSize = 14;
const double _statusSize = 13;

/// Books as covers side by side, at least two in a row. The title is on the cover.
class LibraryBookGrid extends StatelessWidget {
  const LibraryBookGrid({
    required this.books,
    required this.coverWidth,
    required this.onTap,
    super.key,
  });

  final List<LibraryBook> books;

  /// The width of a cover where a column has room for it.
  final double coverWidth;
  final ValueChanged<LibraryBook> onTap;

  @override
  Widget build(BuildContext context) {
    final scaler = MediaQuery.textScalerOf(context);
    // The author and the status, a line each.
    final textHeight = (scaler.scale(_authorSize) + scaler.scale(_statusSize)) * _lineHeight;
    return SliverLayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.crossAxisExtent;
        final columns = math.max(2, (width + _columnGap) ~/ (coverWidth + _columnGap));
        final cover = math.min(coverWidth, (width - (columns - 1) * _columnGap) / columns);
        return SliverGrid.builder(
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: columns,
            crossAxisSpacing: _columnGap,
            mainAxisSpacing: _columnGap,
            mainAxisExtent: cover * 1.5 + _textGap + textHeight.ceilToDouble() + 4,
          ),
          itemCount: books.length,
          itemBuilder: (context, index) => Align(
            key: ValueKey<int>(books[index].id),
            alignment: Alignment.topLeft,
            child: SizedBox(
              width: cover,
              child: _Cell(book: books[index], onTap: () => onTap(books[index])),
            ),
          ),
        );
      },
    );
  }
}

class _Cell extends StatelessWidget {
  const _Cell({required this.book, required this.onTap});

  final LibraryBook book;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final muted = context.colors.muted;
    Widget line(String text, double size) => Text(
      text,
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      style: TextStyle(fontSize: size, height: _lineHeight, color: muted),
    );
    return BookMenu(
      book: book,
      builder: (context, actions) => MergeSemantics(
        child: Semantics(
          button: true,
          customSemanticsActions: actions,
          child: InkWell(
            onTap: onTap,
            borderRadius: BorderRadius.circular(6),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                // The cover is a drawing to a screen reader: the book is named here.
                Semantics(
                  label: book.title,
                  child: BookCover(
                    title: book.title,
                    colorIndex: book.colorIndex,
                    progress: book.progress,
                  ),
                ),
                const SizedBox(height: _textGap),
                if (book.author case final String author) line(author, _authorSize),
                line(bookStatus(Localization.of(context), book), _statusSize),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
