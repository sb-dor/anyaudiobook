import 'package:anyaudiobook/_core/localization/localization.dart';
import 'package:anyaudiobook/_core/navigation/app_navigator.dart';
import 'package:anyaudiobook/initialization/widget/dependencies_scope.dart';
import 'package:anyaudiobook/listening/bloc/listening_bloc.dart';
import 'package:anyaudiobook/listening/models/listening_book.dart';
import 'package:anyaudiobook/listening/widgets/book_text_view.dart';
import 'package:anyaudiobook/listening/widgets/contents_sheet.dart';
import 'package:anyaudiobook/listening/widgets/listening_keys.dart';
import 'package:anyaudiobook/listening/widgets/listening_layout_view.dart';
import 'package:anyaudiobook/listening/widgets/notes_pane.dart';
import 'package:anyaudiobook/listening/widgets/player_icon.dart';
import 'package:anyaudiobook/listening/widgets/reading_look_sheet.dart';
import 'package:anyaudiobook/narration/data/book_narrator.dart';
import 'package:anyaudiobook/notes/bloc/notes_bloc.dart';
import 'package:anyaudiobook/notes/models/book_note.dart';
import 'package:anyaudiobook/saved_places/bloc/saved_places_bloc.dart';
import 'package:anyaudiobook/settings/bloc/settings_bloc.dart';
import 'package:anyaudiobook/settings/models/app_settings.dart';
import 'package:anyaudiobook/voices/widgets/voice_download_status.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ui/ui.dart' show AppColorsContext, AppFonts, UiButton;

/// The player: the text of the book, which follows the voice, the buttons, and the chapters and notes
/// where the window has room for them.
class ListeningScreen extends StatefulWidget {
  const ListeningScreen({
    required this.bloc,
    required this.bookId,
    required this.failed,
    required this.onTryAgain,
    super.key,
  });

  final ListeningBloc bloc;
  final int bookId;

  /// Whether the book could not be opened.
  final bool failed;

  final VoidCallback onTryAgain;

  @override
  State<ListeningScreen> createState() => _ListeningScreenState();
}

class _ListeningScreenState extends State<ListeningScreen> {
  /// Keeps the text, with its place, as it goes from one layout to another.
  final GlobalKey _textKey = GlobalKey(debugLabel: 'the text of the book');
  final BookTextController _text = BookTextController();

  /// What the pane shows in a window with room for one: it stays when the window has none.
  ListeningPane _pane = ListeningPane.notes;

  /// The book of this page: the one before may still be open for a moment.
  ListeningBook? _bookOf(ListeningState state) =>
      state.data.book?.id == widget.bookId ? state.data.book : null;

  @override
  Widget build(BuildContext context) {
    final bloc = widget.bloc;
    return Scaffold(
      body: ListeningKeys(
        bloc: bloc,
        child: BlocSelector<ListeningBloc, ListeningState, ({ListeningBook? book, bool hasVoices})>(
          bloc: bloc,
          selector: (state) => (book: _bookOf(state), hasVoices: state.data.hasVoices),
          builder: (context, now) {
            final book = now.book;
            return ListeningLayoutView(
              back: UiButton.icon(
                icon: Icons.arrow_back,
                label: Localization.of(context).backButton,
                onPressed: () => AppNavigator.pop(context),
              ),
              title: _Title(bloc: bloc, book: book),
              contents: _ContentsButton(
                onPressed: book == null
                    ? null
                    : () =>
                          showContentsSheet(context, bloc: bloc, book: book, onOpened: _text.goTo),
              ),
              look: const _LookButton(),
              text: (padding) => switch (book) {
                null when widget.failed => _NotOpened(onTryAgain: widget.onTryAgain),
                null => const SizedBox.shrink(),
                _ when book.sentences.isEmpty => const SizedBox.shrink(),
                _ => _Text(
                  key: _textKey,
                  bloc: bloc,
                  controller: _text,
                  book: book,
                  padding: padding,
                ),
              },
              message: _Messages(bloc: bloc),
              chapters: (padding) => switch (book) {
                null => const SizedBox.shrink(),
                _ => ChaptersOfBook(bloc: bloc, book: book, onOpened: _text.goTo, padding: padding),
              },
              notes: (padding) => switch (book) {
                null => const SizedBox.shrink(),
                _ => NotesPane(bloc: bloc, book: book, onOpened: _text.goTo, padding: padding),
              },
              download: now.hasVoices ? null : const VoiceDownloadStatus(),
              pane: _pane,
              onPaneChanged: (pane) => setState(() => _pane = pane),
            );
          },
        ),
      ),
    );
  }
}

/// The text of [book], in the size of the settings.
class _Text extends StatelessWidget {
  const _Text({
    required this.bloc,
    required this.controller,
    required this.book,
    required this.padding,
    super.key,
  });

  final ListeningBloc bloc;
  final BookTextController controller;
  final ListeningBook book;
  final EdgeInsets padding;

  @override
  Widget build(BuildContext context) => BlocSelector<SettingsBloc, SettingsState, int>(
    bloc: DependenciesScope.of(context).settingsBloc,
    selector: (state) => state.data.readingSize,
    builder: (context, size) => BlocSelector<ListeningBloc, ListeningState, int>(
      bloc: bloc,
      selector: (state) => state.data.sentence,
      builder: (context, sentence) => BlocSelector<NotesBloc, NotesState, List<BookNote>?>(
        selector: (state) => state.data.notes,
        builder: (context, notes) => BookTextView(
          controller: controller,
          book: book,
          sentence: sentence,
          noted: <int>{...?notes?.map((note) => note.sentence)},
          textSize: AppSettings.readingSizes[size],
          padding: padding,
          onSentenceTap: (sentence) => bloc.add(ListeningEvent.jumpTo(sentence)),
        ),
      ),
    ),
  );
}

/// The title of [book], and the chapter that is read.
class _Title extends StatelessWidget {
  const _Title({required this.bloc, required this.book});

  final ListeningBloc bloc;
  final ListeningBook? book;

  @override
  Widget build(BuildContext context) => switch (book) {
    null => const SizedBox.shrink(),
    final book => Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Semantics(
            header: true,
            child: Text(
              book.title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
            ),
          ),
          // The only thing here that changes as the voice goes on.
          BlocSelector<ListeningBloc, ListeningState, int>(
            bloc: bloc,
            selector: (state) => book.chapterOf(state.data.sentence),
            builder: (context, chapter) => Text(
              Localization.of(context).libraryChapterOf(chapter + 1, book.chapters.length),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(fontSize: 13, color: context.colors.muted),
            ),
          ),
        ],
      ),
    ),
  };
}

/// Opens the chapters and the saved places.
class _ContentsButton extends StatelessWidget {
  const _ContentsButton({required this.onPressed});

  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return _HeaderButton(
      label: Localization.of(context).listeningContents,
      onPressed: onPressed,
      child: PlayerIcon(
        PlayerIcons.chapters,
        size: 24,
        color: onPressed == null ? colors.muted : colors.ink,
      ),
    );
  }
}

/// "Aa".
class _LookButton extends StatelessWidget {
  const _LookButton();

  @override
  Widget build(BuildContext context) => _HeaderButton(
    label: Localization.of(context).listeningLook,
    onPressed: () => showReadingLookSheet(context),
    child: Text(
      'Aa',
      textScaler: TextScaler.noScaling,
      style: TextStyle(
        fontFamily: AppFonts.reading,
        package: AppFonts.package,
        fontSize: 20,
        fontWeight: FontWeight.w600,
        fontVariations: const <FontVariation>[FontVariation('opsz', 20)],
        color: context.colors.ink,
      ),
    ),
  );
}

/// A button after the title, with a picture of ours.
class _HeaderButton extends StatelessWidget {
  const _HeaderButton({required this.label, required this.onPressed, required this.child});

  /// What a screen reader says.
  final String label;

  final VoidCallback? onPressed;
  final Widget child;

  @override
  Widget build(BuildContext context) => Semantics(
    container: true,
    button: true,
    enabled: onPressed != null,
    label: label,
    onTap: onPressed,
    excludeSemantics: true,
    child: Material(
      type: MaterialType.transparency,
      child: InkWell(
        onTap: onPressed,
        borderRadius: BorderRadius.circular(14),
        child: SizedBox.square(dimension: 48, child: Center(child: child)),
      ),
    ),
  );
}

class _NotOpened extends StatelessWidget {
  const _NotOpened({required this.onTryAgain});

  final VoidCallback onTryAgain;

  @override
  Widget build(BuildContext context) {
    final localization = Localization.of(context);
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          spacing: 16,
          children: <Widget>[
            Semantics(
              liveRegion: true,
              child: Text(
                localization.somethingWentWrong,
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 17, color: context.colors.muted),
              ),
            ),
            UiButton.secondary(label: localization.tryAgainButton, onPressed: onTryAgain),
          ],
        ),
      ),
    );
  }
}

/// Says what went wrong: why the voice has stopped by itself, and that a place could not be saved.
class _Messages extends StatelessWidget {
  const _Messages({required this.bloc});

  final ListeningBloc bloc;

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: <Widget>[
      BlocSelector<ListeningBloc, ListeningState, bool>(
        bloc: bloc,
        selector: (state) => state.data.status == NarrationStatus.failed,
        builder: (context, failed) =>
            failed ? _Message(Localization.of(context).listeningFailed) : const SizedBox.shrink(),
      ),
      BlocSelector<SavedPlacesBloc, SavedPlacesState, bool>(
        selector: (state) => state.data.notChanged,
        builder: (context, notChanged) => notChanged
            ? _Message(Localization.of(context).savedPlaceNotChanged)
            : const SizedBox.shrink(),
      ),
    ],
  );
}

class _Message extends StatelessWidget {
  const _Message(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(24, 8, 24, 12),
    child: Semantics(
      liveRegion: true,
      child: Text(
        text,
        style: TextStyle(fontSize: 14, height: 1.4, color: Theme.of(context).colorScheme.error),
      ),
    ),
  );
}
