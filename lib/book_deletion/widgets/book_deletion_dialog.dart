import 'package:anyaudiobook/_core/layout/fold_side.dart';
import 'package:anyaudiobook/_core/localization/localization.dart';
import 'package:anyaudiobook/book_deletion/bloc/book_deletion_bloc.dart';
import 'package:anyaudiobook/book_deletion/data/book_deletion_repository.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ui/ui.dart' show AppColorsContext;

/// Asks before a book is deleted, naming what goes with it; says when it could not be.
class BookDeletionDialog extends StatelessWidget {
  const BookDeletionDialog({required this.title, super.key});

  /// The title of the book.
  final String title;

  @override
  Widget build(BuildContext context) => BlocConsumer<BookDeletionBloc, BookDeletionState>(
    listenWhen: (previous, state) => !previous.data.deleted && state.data.deleted,
    listener: (context, state) => Navigator.pop(context),
    builder: (context, state) {
      final localization = Localization.of(context);
      final bloc = context.read<BookDeletionBloc>();
      final data = state.data;
      final losses = data.losses;
      final busy = state is BookDeletion$ProcessingState || data.deleted;
      final buttonStyle = TextButton.styleFrom(
        minimumSize: const Size(48, 48),
        visualDensity: VisualDensity.standard,
      );
      return PopScope(
        canPop: !busy,
        child: AlertDialog(
          insetPadding: dialogInsetsOf(context),
          // A title may be 200 characters: what goes with the book, and why it could not be
          // deleted, stay in sight under it.
          title: Text(
            localization.bookDeleteQuestion(title),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 12,
            children: <Widget>[
              if (losses != null)
                Flexible(
                  child: SingleChildScrollView(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      spacing: 12,
                      children: <Widget>[
                        Text(_lossesText(context, losses)),
                        Text(
                          localization.bookDeleteFileKept,
                          style: TextStyle(color: context.colors.muted),
                        ),
                      ],
                    ),
                  ),
                ),
              // Outside what scrolls, by the buttons.
              if (data.error != null)
                Semantics(
                  liveRegion: true,
                  child: Text(
                    losses == null ? localization.somethingWentWrong : localization.bookNotDeleted,
                    style: TextStyle(color: Theme.of(context).colorScheme.error),
                  ),
                ),
              if (losses == null && data.error != null)
                TextButton(
                  style: buttonStyle,
                  onPressed: () => bloc.add(const BookDeletionEvent.load()),
                  child: Text(localization.tryAgainButton),
                ),
            ],
          ),
          actions: <Widget>[
            TextButton(
              style: buttonStyle,
              onPressed: busy ? null : () => Navigator.pop(context),
              child: Text(localization.cancelButton),
            ),
            TextButton(
              style: buttonStyle.copyWith(
                foregroundColor: WidgetStateProperty.resolveWith(
                  (states) => states.contains(WidgetState.disabled)
                      ? null
                      : Theme.of(context).colorScheme.error,
                ),
              ),
              // Not before it is known what would go.
              onPressed: busy || losses == null
                  ? null
                  : () => bloc.add(const BookDeletionEvent.delete()),
              child: Text(localization.deleteButton),
            ),
          ],
        ),
      );
    },
  );
}

String _lossesText(BuildContext context, BookLosses losses) {
  final localization = Localization.of(context);
  return switch (losses) {
    (notes: 0, savedPlaces: 0) => localization.bookDeleteOnly,
    (notes: 0, savedPlaces: _) => localization.bookDeletePlaces,
    (:final notes, savedPlaces: 0) => localization.bookDeleteNotes(notes),
    (:final notes, savedPlaces: _) => localization.bookDeleteNotesAndPlaces(notes),
  };
}
