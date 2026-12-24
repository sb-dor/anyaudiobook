import 'package:anyaudiobook/_core/localization/localization.dart';
import 'package:anyaudiobook/_core/navigation/app_navigator.dart';
import 'package:anyaudiobook/_core/navigation/app_pages.dart';
import 'package:anyaudiobook/book_adding/models/book_draft.dart';
import 'package:anyaudiobook/book_adding/widgets/book_fields.dart';
import 'package:anyaudiobook/book_adding/widgets/page_frame.dart';
import 'package:anyaudiobook/book_details/bloc/book_details_bloc.dart';
import 'package:anyaudiobook/book_details/models/book_details.dart';
import 'package:anyaudiobook/initialization/widget/dependencies_scope.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ui/ui.dart' show AppColorsContext, UiButton;

/// The title, author, language and voice of a book in the library, to change and save, and its
/// chapters, to look at.
class BookDetailsScreen extends StatefulWidget {
  const BookDetailsScreen({super.key});

  @override
  State<BookDetailsScreen> createState() => _BookDetailsScreenState();
}

class _BookDetailsScreenState extends State<BookDetailsScreen> {
  /// What the user settled on, and the book as it was read; made when the book has come.
  ValueNotifier<BookDraft>? _draft;
  BookDraft? _original;

  @override
  void dispose() {
    _draft?.dispose();
    super.dispose();
  }

  /// Whether leaving now would lose something.
  bool _changed(BookDetailsData data) => !data.gone && _draft != null && _draft!.value != _original;

  void _leave() =>
      AppNavigator.change(context, (pages) => [...pages.where((page) => page is! BookDetailsPage)]);

  Future<void> _askToDiscard() async {
    final localization = Localization.of(context);
    final discard = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(localization.discardTitle),
        scrollable: true,
        actions: <Widget>[
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(localization.discardKeep),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(localization.discardButton),
          ),
        ],
      ),
    );
    if ((discard ?? false) && mounted) _leave();
  }

  void _save(BookDraft draft) => context.read<BookDetailsBloc>().add(
    BookDetailsEvent.save(
      title: draft.title,
      author: draft.author,
      language: draft.language,
      voice: draft.voice,
    ),
  );

  @override
  Widget build(BuildContext context) => BlocConsumer<BookDetailsBloc, BookDetailsState>(
    listenWhen: (previous, state) => !previous.data.saved && state.data.saved,
    listener: (context, state) => _leave(),
    builder: (context, state) {
      final localization = Localization.of(context);
      final data = state.data;
      final book = data.book;
      if (data.gone) {
        return _Notice(text: localization.bookGone);
      }
      if (book == null) {
        return data.error == null
            // The book comes within a frame or two: nothing to wait for on screen.
            ? const _Notice()
            : _Notice(
                text: localization.somethingWentWrong,
                retry: () => context.read<BookDetailsBloc>().add(const BookDetailsEvent.load()),
              );
      }
      return _book(context, state, book);
    },
  );

  Widget _book(BuildContext context, BookDetailsState state, BookDetails book) {
    final localization = Localization.of(context);
    final original = _original ??= BookDraft(
      title: book.title,
      author: book.author,
      language: book.language,
      voice: book.voice,
    );
    final draft = _draft ??= ValueNotifier<BookDraft>(original);
    final saving = state is BookDetails$ProcessingState || state.data.saved;
    final settings = DependenciesScope.of(context).settingsBloc;
    return ListenableBuilder(
      listenable: draft,
      builder: (context, _) {
        final changed = _changed(state.data);
        return PopScope(
          canPop: !saving && !changed,
          onPopInvokedWithResult: (didPop, _) {
            if (!didPop && !saving) _askToDiscard();
          },
          child: PageFrame(
            closeLabel: localization.closeButton,
            // Through the PopScope, as the system back goes.
            onClose: saving ? null : () => Navigator.maybePop(context),
            actions: <Widget>[
              // Over the button, where it is in sight and it is at hand.
              if (state.data.error != null)
                Semantics(
                  liveRegion: true,
                  child: Text(
                    localization.bookChangesNotSaved,
                    style: TextStyle(fontSize: 15, height: 1.5, color: context.colors.ink),
                  ),
                ),
              UiButton.primary(
                label: localization.saveButton,
                onPressed: saving || !changed ? null : () => _save(draft.value),
              ),
            ],
            children: <Widget>[
              Semantics(
                header: true,
                child: Text(
                  localization.bookDetails,
                  style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w700),
                ),
              ),
              const SizedBox(height: 16),
              BookFields(
                draft: draft,
                fallbackTitle: original.title,
                chapters: book.chapters,
                colorIndex: book.colorIndex,
                progress: book.progress,
                defaultVoice: settings.state.data.defaultVoice,
                enabled: !saving,
              ),
            ],
          ),
        );
      },
    );
  }
}

/// A page with no book to show: it is being read, could not be, or is gone.
class _Notice extends StatelessWidget {
  const _Notice({this.text, this.retry});

  final String? text;
  final VoidCallback? retry;

  @override
  Widget build(BuildContext context) {
    final localization = Localization.of(context);
    return PageFrame(
      closeLabel: localization.closeButton,
      onClose: () => AppNavigator.pop(context),
      centered: true,
      actions: <Widget>[
        if (retry case final VoidCallback retry)
          UiButton.secondary(label: localization.tryAgainButton, onPressed: retry),
      ],
      children: <Widget>[
        if (text case final String text)
          Semantics(
            liveRegion: true,
            child: Text(
              text,
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 17, height: 1.5, color: context.colors.muted),
            ),
          ),
      ],
    );
  }
}
