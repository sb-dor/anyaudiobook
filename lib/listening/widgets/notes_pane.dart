import 'package:anyaudiobook/_core/localization/localization.dart';
import 'package:anyaudiobook/_core/widget/not_read.dart';
import 'package:anyaudiobook/listening/bloc/listening_bloc.dart';
import 'package:anyaudiobook/listening/models/listening_book.dart';
import 'package:anyaudiobook/listening/widgets/pane_title.dart';
import 'package:anyaudiobook/listening/widgets/text_direction_of.dart';
import 'package:anyaudiobook/note_editing/widgets/note_editing_config_widget.dart';
import 'package:anyaudiobook/notes/bloc/notes_bloc.dart';
import 'package:anyaudiobook/notes/models/book_note.dart';
import 'package:anyaudiobook/notes/widgets/note_card.dart';
import 'package:anyaudiobook/saved_places/widgets/saved_places_sliver.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ui/ui.dart' show AppColorsContext;

/// The notes in the chapter that is read, and under them the saved places of the whole book, with a
/// title of their own. It fills the room it gets.
class NotesPane extends StatelessWidget {
  const NotesPane({
    required this.bloc,
    required this.book,
    required this.onOpened,
    this.padding = const EdgeInsets.fromLTRB(24, 0, 24, 20),
    super.key,
  });

  final ListeningBloc bloc;
  final ListeningBook book;

  /// Called with the sentence the voice is to go to.
  final ValueChanged<int> onOpened;

  final EdgeInsets padding;

  void _play(BookNote note) {
    onOpened(note.sentence);
    bloc.add(const ListeningEvent.play());
  }

  @override
  Widget build(BuildContext context) => CustomScrollView(
    slivers: <Widget>[
      SliverPadding(
        padding: padding.copyWith(bottom: 24),
        sliver: BlocSelector<ListeningBloc, ListeningState, int>(
          bloc: bloc,
          selector: (state) => book.chapterOf(state.data.sentence) + 1,
          builder: (context, chapter) => _NotesOfChapter(chapter: chapter, onPlayed: _play),
        ),
      ),
      // Also over an empty list: it says what the words under it are about.
      SliverPadding(
        padding: padding.copyWith(top: 0, bottom: 10),
        sliver: SliverToBoxAdapter(child: PaneTitle(Localization.of(context).savedPlacesInBook)),
      ),
      SliverPadding(
        padding: padding.copyWith(top: 0),
        sliver: SavedPlacesSliver(
          look: SavedPlaceLook.line,
          direction: textDirectionOf(book),
          onOpened: (place) => onOpened(place.sentence),
        ),
      ),
    ],
  );
}

/// The notes in the [chapter] with this number.
class _NotesOfChapter extends StatelessWidget {
  const _NotesOfChapter({required this.chapter, required this.onPlayed});

  final int chapter;
  final ValueChanged<BookNote> onPlayed;

  @override
  Widget build(BuildContext context) => BlocBuilder<NotesBloc, NotesState>(
    buildWhen: (previous, state) => previous.data != state.data,
    builder: (context, state) {
      final notes = state.data.notes?.where((note) => note.chapter == chapter).toList();
      return switch (notes) {
        null when state.data.error != null => SliverToBoxAdapter(
          child: NotRead(onTryAgain: () => context.read<NotesBloc>().add(const NotesEvent.load())),
        ),
        null => const SliverToBoxAdapter(),
        [] => SliverToBoxAdapter(
          child: Text(
            Localization.of(context).listeningNoNotes,
            style: TextStyle(fontSize: 15, height: 1.45, color: context.colors.muted),
          ),
        ),
        final notes => SliverList.separated(
          itemCount: notes.length,
          separatorBuilder: (_, _) => const SizedBox(height: 14),
          itemBuilder: (context, index) {
            final note = notes[index];
            return NoteCard(
              key: ValueKey<int>(note.id),
              note: note,
              onOpened: () => NoteEditingConfigWidget.show(
                context,
                bookId: note.bookId,
                sentence: note.sentence,
                id: note.id,
                startsWriting: false,
              ),
              onPlayed: () => onPlayed(note),
            );
          },
        ),
      };
    },
  );
}
