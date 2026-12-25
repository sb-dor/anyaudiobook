import 'dart:math' as math;

import 'package:anyaudiobook/_core/localization/localization.dart';
import 'package:anyaudiobook/library/models/library_book.dart';
import 'package:anyaudiobook/library/widgets/book_menu.dart';
import 'package:anyaudiobook/library/widgets/book_status.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ui/ui.dart' show AppColors, AppColorsContext, AppFonts, BookCover;

/// The words beside the cover, in text of the usual size, that leave the button its longest word.
const double _wordsMinWidth = 170;

const double _gap = 16;

/// The book opened last: where it stopped, and the button that goes on. Of a book not opened yet,
/// the button that starts it.
class ContinueCard extends StatelessWidget {
  const ContinueCard({
    required this.book,
    required this.coverWidth,
    required this.onContinue,
    super.key,
  });

  final LibraryBook book;

  /// The width of the cover where the card has room for it.
  final double coverWidth;

  final VoidCallback onContinue;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final localization = Localization.of(context);
    final opened = book.openedAt != null;
    return BookMenu(
      book: book,
      builder: (context, actions) => DecoratedBox(
        decoration: BoxDecoration(
          color: colors.surface,
          border: Border.all(color: colors.line),
          borderRadius: BorderRadius.circular(20),
        ),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: LayoutBuilder(
            builder: (context, constraints) {
              // The words keep the larger part of a narrow card.
              final width = math.min(coverWidth, (constraints.maxWidth * .4).floorToDouble());
              final words = constraints.maxWidth - width - _gap;
              // Under the cover and the words the button has all of the width.
              final narrow = words < _wordsMinWidth * MediaQuery.textScalerOf(context).scale(1);
              final label = Text(
                opened ? localization.continueButton : localization.bookStartListening,
              );
              final button = FilledButton.icon(
                onPressed: onContinue,
                style: FilledButton.styleFrom(
                  backgroundColor: colors.voice,
                  // Ink of the day: the yellow is light in both themes.
                  foregroundColor: AppColors.light.ink,
                  minimumSize: const Size(48, 48),
                  padding: const EdgeInsets.fromLTRB(14, 8, 20, 8),
                  shape: const StadiumBorder(),
                  visualDensity: VisualDensity.standard,
                  textStyle: Theme.of(context).textTheme.labelLarge
                      ?.copyWith(fontSize: 16, fontWeight: FontWeight.w700, letterSpacing: 0),
                ),
                icon: const Icon(Icons.play_arrow_rounded, size: 22),
                // With all of the width there is no more to give: large text shrinks to it.
                label: narrow ? FittedBox(fit: BoxFit.scaleDown, child: label) : label,
              );
              final row = Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: _gap,
                children: <Widget>[
                  SizedBox(
                    width: width,
                    height: width * 1.5,
                    child: BookCover(
                      title: book.title,
                      colorIndex: book.colorIndex,
                      progress: book.progress,
                    ),
                  ),
                  Expanded(
                    // As tall as the cover at least, so that the button stands level with its foot.
                    child: ConstrainedBox(
                      constraints: BoxConstraints(minHeight: width * 1.5),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        spacing: 10,
                        children: <Widget>[
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            spacing: 10,
                            children: <Widget>[
                              MergeSemantics(
                                child: Semantics(
                                  customSemanticsActions: actions,
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    spacing: 4,
                                    children: <Widget>[
                                      Text(
                                        book.title,
                                        maxLines: 4,
                                        overflow: TextOverflow.ellipsis,
                                        style: const TextStyle(
                                          fontSize: 17,
                                          height: 1.25,
                                          fontWeight: FontWeight.w700,
                                        ),
                                      ),
                                      Text(
                                        bookStatus(localization, book),
                                        style: TextStyle(fontSize: 13, color: colors.muted),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                              if (book.currentQuote case final String quote when opened)
                                Text.rich(
                                  TextSpan(
                                    text: quote,
                                    style: TextStyle(
                                      backgroundColor: colors.spokenBackground,
                                      color: colors.spokenInk,
                                    ),
                                  ),
                                  maxLines: 3,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    fontFamily: AppFonts.reading,
                                    package: AppFonts.package,
                                    fontSize: 15,
                                    height: 1.55,
                                  ),
                                ),
                            ],
                          ),
                          if (!narrow) button,
                        ],
                      ),
                    ),
                  ),
                ],
              );
              return narrow
                  ? Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      spacing: _gap,
                      children: <Widget>[row, button],
                    )
                  : row;
            },
          ),
        ),
      ),
    );
  }
}
