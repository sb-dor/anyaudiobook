import 'package:anyaudiobook/_core/layout/fold_side.dart';
import 'package:anyaudiobook/_core/localization/localization.dart';
import 'package:anyaudiobook/_core/navigation/app_navigator.dart';
import 'package:anyaudiobook/_core/navigation/app_pages.dart';
import 'package:anyaudiobook/_core/widget/book_fields.dart';
import 'package:anyaudiobook/_core/widget/page_frame.dart';
import 'package:anyaudiobook/book_adding/models/book_draft.dart';
import 'package:anyaudiobook/book_details/bloc/book_details_bloc.dart';
import 'package:anyaudiobook/book_details/models/book_details.dart';
import 'package:anyaudiobook/initialization/widget/dependencies_scope.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ui/ui.dart' show AppColorsContext, UiButton;

/// The title, author, language and voice of a book in the library, to change and save, and its
/// chapters, to look at.
class BookDetailsScreen extends StatelessWidget {
  const BookDetailsScreen({super.key});

  @override
  Widget build(BuildContext context) => BlocConsumer<BookDetailsBloc, BookDetailsState>(
    listenWhen: (previous, state) => !previous.data.saved && state.data.saved,
    listener: (context, state) => _leave(context),
    builder: (context, state) {
      final localization = Localization.of(context);
      final data = state.data;
      if (data.gone) return _Notice(text: localization.bookGone);
      if (data.book case final BookDetails book) {
        return _Book(
          book: book,
          saving: state is BookDetails$ProcessingState || data.saved,
          failed: data.error != null,
        );
      }
      return data.error == null
          // The book comes within a frame or two: nothing to wait for on screen.
          ? const _Notice()
          : _Notice(
              text: localization.somethingWentWrong,
              retry: () => context.read<BookDetailsBloc>().add(const BookDetailsEvent.load()),
            );
    },
  );
}

void _leave(BuildContext context) =>
    AppNavigator.change(context, (pages) => [...pages.where((page) => page is! BookDetailsPage)]);

/// The fields of a book that has been read, and the way to save them.
class _Book extends StatefulWidget {
  const _Book({required this.book, required this.saving, required this.failed});

  final BookDetails book;

  /// The changes are being stored: nothing can be changed, and the page cannot be left.
  final bool saving;

  /// The last save failed.
  final bool failed;

  @override
  State<_Book> createState() => _BookState();
}

class _BookState extends State<_Book> {
  /// The book as it was read, and what the user has settled on.
  late final BookDraft _original = BookDraft(
    title: widget.book.title,
    author: widget.book.author,
    language: widget.book.language,
    voice: widget.book.voice,
  );
  late final ValueNotifier<BookDraft> _draft = ValueNotifier<BookDraft>(_original);

  @override
  void dispose() {
    _draft.dispose();
    super.dispose();
  }

  Future<void> _askToDiscard() async {
    final localization = Localization.of(context);
    final discard = await showDialog<bool>(
      context: context,
      anchorPoint: foldAnchorOf(context),
      builder: (context) => AlertDialog(
        insetPadding: dialogInsetsOf(context),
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
    if ((discard ?? false) && mounted) _leave(context);
  }

  void _save() {
    final draft = _draft.value;
    context.read<BookDetailsBloc>().add(
      BookDetailsEvent.save(
        title: draft.title,
        author: draft.author,
        language: draft.language,
        voice: draft.voice,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final localization = Localization.of(context);
    final book = widget.book;
    final saving = widget.saving;
    final settings = DependenciesScope.of(context).settingsBloc;
    return ListenableBuilder(
      listenable: _draft,
      builder: (context, _) {
        // Whether leaving now would lose something.
        final changed = _draft.value != _original;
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
              // Over the button, where it is at hand.
              if (widget.failed) _SaveFailed(localization.bookChangesNotSaved),
              UiButton.primary(
                label: localization.saveButton,
                onPressed: saving || !changed ? null : _save,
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
                draft: _draft,
                fallbackTitle: _original.title,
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

/// Says that the save failed, and scrolls itself into sight when it comes: it makes the page
/// taller, and in a low window would end up below its edge.
class _SaveFailed extends StatefulWidget {
  const _SaveFailed(this.text);

  final String text;

  @override
  State<_SaveFailed> createState() => _SaveFailedState();
}

class _SaveFailedState extends State<_SaveFailed> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      Scrollable.ensureVisible(
        context,
        alignmentPolicy: ScrollPositionAlignmentPolicy.keepVisibleAtEnd,
      ).ignore();
    });
  }

  @override
  Widget build(BuildContext context) => Semantics(
    liveRegion: true,
    child: Text(
      widget.text,
      style: TextStyle(fontSize: 15, height: 1.5, color: context.colors.ink),
    ),
  );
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
