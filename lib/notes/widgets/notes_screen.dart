import 'dart:math' as math;

import 'package:anyaudiobook/_core/layout/fold_side.dart';
import 'package:anyaudiobook/_core/layout/listening_layout.dart';
import 'package:anyaudiobook/_core/localization/localization.dart';
import 'package:anyaudiobook/_core/navigation/app_navigator.dart';
import 'package:anyaudiobook/_core/navigation/app_pages.dart';
import 'package:anyaudiobook/_core/widget/beside_fold.dart';
import 'package:anyaudiobook/_core/widget/not_read.dart';
import 'package:anyaudiobook/note_editing/widgets/note_editing_config_widget.dart';
import 'package:anyaudiobook/notes/bloc/notes_bloc.dart';
import 'package:anyaudiobook/notes/models/book_note.dart';
import 'package:anyaudiobook/notes/widgets/note_card.dart';
import 'package:anyaudiobook/notes/widgets/note_detail.dart';
import 'package:anyaudiobook/notes/widgets/note_passage_config_widget.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ui/ui.dart' show AppColorsContext;

/// The widest a list that stands alone is drawn.
const double _readingWidth = 560;

/// The width of the list beside a note in a window with room for columns.
const double _columnWidth = 420;

/// Lower than this, and by [_detailMinTextHeight] more for text of the usual size, the part below a
/// fold has no room for a note.
const double _detailMinHeight = 80;
const double _detailMinTextHeight = 120;

/// The Notes tab: all notes by book. Where there is room, the chosen one stands beside them, or below
/// a fold that runs across; elsewhere it opens in a sheet.
class NotesScreen extends StatefulWidget {
  const NotesScreen({super.key});

  @override
  State<NotesScreen> createState() => _NotesScreenState();
}

class _NotesScreenState extends State<NotesScreen> {
  /// The note that was chosen, and its place in the list: when it is gone, the one there is shown.
  ({int id, int index}) _chosen = (id: -1, index: 0);

  BookNote _shownOf(List<BookNote> notes) =>
      notes.where((note) => note.id == _chosen.id).firstOrNull ??
      notes[math.min(_chosen.index, notes.length - 1)];

  void _choose(List<BookNote> notes, BookNote note) =>
      setState(() => _chosen = (id: note.id, index: notes.indexOf(note)));

  static void _open(BuildContext context, BookNote note) => NoteEditingConfigWidget.show(
    context,
    bookId: note.bookId,
    sentence: note.sentence,
    id: note.id,
    startsWriting: false,
  );

  static void _play(BuildContext context, BookNote note) =>
      AppNavigator.rootOf(context)
          ?.show(ListeningPage(note.bookId, sentence: note.sentence, play: true));

  Widget _buildList(BuildContext context, List<BookNote> notes, {bool hasDetail = false}) => _List(
    notes: notes,
    shown: hasDetail ? _shownOf(notes) : null,
    onOpened: (note) => hasDetail ? _choose(notes, note) : _open(context, note),
    onPlayed: (note) => _play(context, note),
  );

  Widget _buildDetail(BuildContext context, List<BookNote> notes) {
    final note = _shownOf(notes);
    return NotePassageConfigWidget(
      key: ValueKey<int>(note.id),
      bookId: note.bookId,
      sentence: note.sentence,
      child: NoteDetail(note: note, onPlayed: () => _play(context, note)),
    );
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    body: BlocBuilder<NotesBloc, NotesState>(
      buildWhen: (previous, state) => previous.data != state.data,
      builder: (context, state) {
        final notes = state.data.notes ?? const <BookNote>[];
        final layout = context.listeningLayout;
        if (layout.panes == ListeningPanes.foldAcross) {
          return _AcrossFold(
            fold: layout.fold!,
            above: (hasDetail) => notes.isEmpty
                ? _WithoutNotes(data: state.data)
                : _buildList(context, notes, hasDetail: hasDetail),
            below: notes.isEmpty ? null : _buildDetail(context, notes),
          );
        }
        return SafeArea(
          bottom: false,
          child: LayoutBuilder(
            builder: (context, constraints) {
              if (notes.isEmpty) return BesideFold(child: _WithoutNotes(data: state.data));
              final gap = layout.fold?.width ?? 0;
              final left = switch (layout.panes) {
                ListeningPanes.chaptersTextNotes => _columnWidth,
                ListeningPanes.textAndPane => leftHalfWidthOf(context),
                ListeningPanes.textOnly || ListeningPanes.foldAcross => constraints.maxWidth,
              };
              final right = constraints.maxWidth - left - gap;
              final textScaler = MediaQuery.textScalerOf(context);
              if (!fitsBesideFold(left, textScaler) || !fitsBesideFold(right, textScaler)) {
                return BesideFold(child: _buildList(context, notes));
              }
              return Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  SizedBox(
                    width: left,
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        border: Border(right: BorderSide(color: context.colors.line)),
                      ),
                      child: _buildList(context, notes, hasDetail: true),
                    ),
                  ),
                  SizedBox(width: gap),
                  Expanded(child: _buildDetail(context, notes)),
                ],
              );
            },
          ),
        );
      },
    ),
  );
}

/// The tab over a [fold] that runs across: [above] it the list, and [below] it the note, where there
/// is room.
class _AcrossFold extends StatelessWidget {
  const _AcrossFold({required this.fold, required this.above, required this.below});

  final Rect fold;

  /// Builds what stands above the fold; `hasDetail` tells that the note stands below it.
  // ignore: avoid_positional_boolean_parameters
  final Widget Function(bool hasDetail) above;

  /// `null` when there is no note.
  final Widget? below;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      final height = constraints.maxHeight;
      final top = math.min(fold.top, height);
      final bottom = math.min(fold.bottom, height);
      final hasDetail =
          below != null &&
          height - bottom - MediaQuery.paddingOf(context).bottom >=
              _detailMinHeight + _detailMinTextHeight * MediaQuery.textScalerOf(context).scale(1);
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          SizedBox(
            height: top,
            child: MediaQuery.removePadding(
              context: context,
              removeBottom: true,
              child: SafeArea(child: above(hasDetail)),
            ),
          ),
          SizedBox(height: bottom - top),
          if (hasDetail) Expanded(child: SafeArea(top: false, bottom: false, child: below!)),
        ],
      );
    },
  );
}

/// The title of the tab over [child].
class _Titled extends StatelessWidget {
  const _Titled({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    // The wide layout with tabs on the left has a larger title.
    final isLarge = context.listeningLayout.tabs == TabsPlace.leftRail;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        Container(
          constraints: BoxConstraints(minHeight: isLarge ? 84 : 72),
          padding: isLarge
              ? const EdgeInsets.fromLTRB(24, 24, 24, 8)
              : const EdgeInsets.fromLTRB(24, 12, 24, 8),
          alignment: Alignment.centerLeft,
          child: Semantics(
            header: true,
            // One word, which large text would break in a narrow window.
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                Localization.of(context).notesTitle,
                style: TextStyle(
                  fontSize: isLarge ? 34 : 30,
                  height: 1.15,
                  fontWeight: FontWeight.w700,
                  letterSpacing: -.3,
                ),
              ),
            ),
          ),
        ),
        Expanded(child: child),
      ],
    );
  }
}

/// All [notes], each book under its title.
class _List extends StatelessWidget {
  const _List({
    required this.notes,
    required this.shown,
    required this.onOpened,
    required this.onPlayed,
  });

  /// At least one.
  final List<BookNote> notes;

  /// The note that stands beside the list; `null` where none does.
  final BookNote? shown;

  final ValueChanged<BookNote> onOpened;
  final ValueChanged<BookNote> onPlayed;

  @override
  Widget build(BuildContext context) {
    final side = shown == null ? 20.0 : 24.0;
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: _readingWidth),
        child: _Titled(
          child: ListView.separated(
            key: const PageStorageKey<String>('notes'),
            padding: EdgeInsets.fromLTRB(side, 8, side, 20 + MediaQuery.paddingOf(context).bottom),
            itemCount: notes.length,
            separatorBuilder: (_, _) => const SizedBox(height: 14),
            itemBuilder: (context, index) {
              final note = notes[index];
              final isFirstOfBook = index == 0 || notes[index - 1].bookId != note.bookId;
              final card = NoteCard(
                key: ValueKey<int>(note.id),
                note: note,
                isSelected: shown == null ? null : shown!.id == note.id,
                onOpened: () => onOpened(note),
                onPlayed: () => onPlayed(note),
              );
              if (!isFirstOfBook) return card;
              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  Padding(
                    padding: EdgeInsets.fromLTRB(24 - side, index == 0 ? 0 : 10, 24 - side, 14),
                    child: Semantics(
                      header: true,
                      child: Text(
                        note.bookTitle,
                        maxLines: 3,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w700),
                      ),
                    ),
                  ),
                  card,
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}

/// How to write a note, or that the notes could not be read.
class _WithoutNotes extends StatelessWidget {
  const _WithoutNotes({required this.data});

  final NotesData data;

  @override
  Widget build(BuildContext context) => _Titled(
    child: SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(24, 8, 24, 20 + MediaQuery.paddingOf(context).bottom),
      child: Align(
        alignment: Alignment.topLeft,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: _readingWidth),
          child: switch (data.notes) {
            null when data.error != null => NotRead(
              onTryAgain: () => context.read<NotesBloc>().add(const NotesEvent.load()),
            ),
            // The first answer comes within a frame or two: nothing to wait for on screen.
            null => null,
            _ => Text(
              Localization.of(context).notesEmpty,
              style: TextStyle(fontSize: 17, height: 1.45, color: context.colors.muted),
            ),
          },
        ),
      ),
    ),
  );
}
