import 'package:anyaudiobook/_core/layout/device_kind.dart';
import 'package:anyaudiobook/_core/localization/localization.dart';
import 'package:anyaudiobook/_core/navigation/app_navigator.dart';
import 'package:anyaudiobook/_core/navigation/app_pages.dart';
import 'package:anyaudiobook/_core/widget/book_fields.dart';
import 'package:anyaudiobook/_core/widget/page_frame.dart';
import 'package:anyaudiobook/book_adding/bloc/book_adding_bloc.dart';
import 'package:anyaudiobook/book_adding/models/book_draft.dart';
import 'package:anyaudiobook/book_adding/models/prepared_book.dart';
import 'package:anyaudiobook/book_adding/widgets/file_mark.dart';
import 'package:anyaudiobook/initialization/widget/dependencies_scope.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ui/ui.dart' show AppColorsContext, UiButton;

/// A chosen file: first being read, then a book to check before it is added.
class BookAddingScreen extends StatefulWidget {
  const BookAddingScreen({required this.colorIndex, super.key});

  final int colorIndex;

  @override
  State<BookAddingScreen> createState() => _BookAddingScreenState();
}

class _BookAddingScreenState extends State<BookAddingScreen> {
  /// What the user settled on; made when the book has been read.
  ValueNotifier<BookDraft>? _draft;

  /// Whether the book is to be listened to once saved.
  bool _listen = false;

  /// Whether this page has sent the user on.
  bool _left = false;

  @override
  void initState() {
    super.initState();
    // The reading may have ended before the page was built.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _follow(context.read<BookAddingBloc>().state.data);
    });
  }

  @override
  void dispose() {
    _draft?.dispose();
    super.dispose();
  }

  /// Goes where [data] leads: to what is wrong with the file, or to the book.
  void _follow(BookAddingData data) {
    // A page on its way out leads nowhere.
    if (_left || !(ModalRoute.of(context)?.isActive ?? true)) return;
    final AppPage? page;
    // A copy that ended with nothing: the page goes, and nothing comes instead.
    if (data.abandoned) {
      page = null;
      // A book that was read and could not be saved stays on the page, to be saved again.
    } else if (data.error != null && data.book == null) {
      page = BookProblemPage(data.problem, noSpace: data.noSpace, colorIndex: widget.colorIndex);
    } else if (data.addedId case final int id) {
      if (data.alreadyAdded) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(Localization.of(context).bookAlreadyAdded)));
        page = ListeningPage(id);
      } else {
        page = _listen ? ListeningPage(id, play: true) : null;
      }
    } else {
      return;
    }
    _left = true;
    AppNavigator.change(
      context,
      // A page of the same book that is there already gives way to this one.
      (pages) => [...pages.where((other) => other is! BookAddingPage && other != page), ?page],
    );
  }

  void _save(BookDraft draft, {required bool listen}) {
    _listen = listen;
    context.read<BookAddingBloc>().add(
      BookAddingEvent.save(
        title: draft.title,
        author: draft.author,
        language: draft.language,
        voice: draft.voice,
      ),
    );
  }

  void _cancel() {
    context.read<BookAddingBloc>().add(const BookAddingEvent.cancel());
    AppNavigator.pop(context);
  }

  @override
  Widget build(BuildContext context) => BlocConsumer<BookAddingBloc, BookAddingState>(
    listener: (context, state) => _follow(state.data),
    builder: (context, state) {
      final book = state.data.book;
      final saving = state is BookAdding$ProcessingState && book != null;
      return PopScope(
        canPop: !saving,
        onPopInvokedWithResult: (didPop, _) {
          if (didPop && !_left) {
            context.read<BookAddingBloc>().add(const BookAddingEvent.cancel());
          }
        },
        child: book == null
            ? _Reading(data: state.data, onCancel: _cancel)
            : _check(
                context,
                book,
                saving: saving || state.data.addedId != null,
                failure: state.data.error == null
                    ? null
                    : _notSaved(context, noSpace: state.data.noSpace),
              ),
      );
    },
  );

  /// Why the book was not saved, in words.
  String _notSaved(BuildContext context, {required bool noSpace}) {
    final localization = Localization.of(context);
    if (!noSpace) return localization.bookNotSaved;
    return switch (deviceKindOf(context)) {
      DeviceKind.phone => localization.bookNotSavedNoSpacePhone,
      DeviceKind.tablet => localization.bookNotSavedNoSpaceTablet,
      DeviceKind.mac => localization.bookNotSavedNoSpaceMac,
    };
  }

  Widget _check(
    BuildContext context,
    PreparedBook book, {
    required bool saving,
    required String? failure,
  }) {
    final localization = Localization.of(context);
    final text = book.text;
    final draft = _draft ??= ValueNotifier<BookDraft>(
      BookDraft(title: text.title, author: text.author, language: text.language, voice: null),
    );
    final settings = DependenciesScope.of(context).settingsBloc;
    // Smaller gaps keep both buttons in sight where height is short.
    final short = MediaQuery.sizeOf(context).height < 700;
    return PageFrame(
      tight: short,
      closeLabel: localization.cancelButton,
      onClose: saving ? null : _cancel,
      actions: <Widget>[
        // Over the buttons, where it is in sight and they are at hand.
        if (failure != null)
          Semantics(
            liveRegion: true,
            child: Text(
              failure,
              style: TextStyle(fontSize: 15, height: 1.5, color: context.colors.ink),
            ),
          ),
        UiButton.primary(
          label: localization.bookStartListening,
          icon: Icons.play_arrow_rounded,
          onPressed: saving ? null : () => _save(draft.value, listen: true),
        ),
        UiButton.secondary(
          label: localization.bookAddToLibrary,
          onPressed: saving ? null : () => _save(draft.value, listen: false),
        ),
      ],
      children: <Widget>[
        BookFields(
          draft: draft,
          fallbackTitle: text.title,
          chapters: <String>[for (final chapter in text.chapters) chapter.title],
          colorIndex: widget.colorIndex,
          defaultVoice: settings.state.data.defaultVoice,
          enabled: !saving,
        ),
        SizedBox(height: short ? 12 : 24),
        Text(
          localization.bookCheckHint,
          style: TextStyle(fontSize: 15, height: 1.5, color: context.colors.muted),
        ),
      ],
    );
  }
}

/// The file is being read: how far, where that can be told, and a way to give up.
class _Reading extends StatelessWidget {
  const _Reading({required this.data, required this.onCancel});

  final BookAddingData data;
  final VoidCallback onCancel;

  @override
  Widget build(BuildContext context) {
    final localization = Localization.of(context);
    final muted = context.colors.muted;
    final total = data.total;
    return PageFrame(
      centered: true,
      actions: <Widget>[UiButton.secondary(label: localization.cancelButton, onPressed: onCancel)],
      children: <Widget>[
        const FileMark(),
        const SizedBox(height: 20),
        Semantics(
          header: true,
          child: Text(
            localization.bookReading,
            style: const TextStyle(fontSize: 28, height: 1.18, fontWeight: FontWeight.w700),
          ),
        ),
        const SizedBox(height: 8),
        if (data.fileName case final String name)
          Text(
            name,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(fontSize: 15, color: muted),
          ),
        const SizedBox(height: 20),
        LinearProgressIndicator(
          value: total == null || total == 0 ? null : data.done / total,
          minHeight: 6,
          borderRadius: BorderRadius.circular(3),
          semanticsLabel: localization.bookReading,
        ),
        const SizedBox(height: 8),
        if (total != null)
          Text(
            localization.bookReadingPage(data.done, total),
            style: TextStyle(fontSize: 15, color: muted),
          ),
      ],
    );
  }
}
