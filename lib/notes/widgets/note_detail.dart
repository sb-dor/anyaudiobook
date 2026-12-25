import 'dart:async';

import 'package:anyaudiobook/_core/localization/localization.dart';
import 'package:anyaudiobook/_core/widget/voice_button.dart';
import 'package:anyaudiobook/listening/widgets/text_direction_of.dart';
import 'package:anyaudiobook/note_deletion/widgets/note_deletion_config_widget.dart';
import 'package:anyaudiobook/note_editing/widgets/note_editing_config_widget.dart';
import 'package:anyaudiobook/notes/bloc/note_passage_bloc.dart';
import 'package:anyaudiobook/notes/models/book_note.dart';
import 'package:anyaudiobook/notes/models/note_passage.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ui/ui.dart' show AppColorsContext, AppFonts, UiButton;

/// The widest the passage and the listener's text are drawn: longer lines are hard to read.
const double _maxWidth = 640;

/// From this width on the margins are the wide ones.
const double _roomyWidth = 520;

/// A whole note with its sentence in the passage it is from, and what can be done with it. It
/// scrolls.
class NoteDetail extends StatelessWidget {
  const NoteDetail({required this.note, required this.onPlayed, super.key});

  final BookNote note;
  final VoidCallback onPlayed;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      final localization = Localization.of(context);
      final colors = context.colors;
      final padding = constraints.maxWidth >= _roomyWidth
          ? const EdgeInsets.symmetric(horizontal: 56, vertical: 40)
          : const EdgeInsets.symmetric(horizontal: 24, vertical: 24);
      return SingleChildScrollView(
        padding: padding + EdgeInsets.only(bottom: MediaQuery.paddingOf(context).bottom),
        child: Align(
          alignment: Alignment.topLeft,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: _maxWidth),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                BlocBuilder<NotePassageBloc, NotePassageState>(
                  builder: (context, state) => _Passage(note: note, passage: state.data),
                ),
                const SizedBox(height: 24),
                Text(
                  localization.noteText,
                  style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 10),
                Container(
                  constraints: const BoxConstraints(minHeight: 140),
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: colors.surface,
                    border: Border.all(color: colors.line, width: 1.5),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Text(
                    note.content,
                    textDirection: directionOfWords(note.content),
                    style: const TextStyle(fontSize: 17, height: 1.5),
                  ),
                ),
                const SizedBox(height: 24),
                Wrap(
                  spacing: 12,
                  runSpacing: 12,
                  children: <Widget>[
                    VoiceButton(label: localization.notePlay, onPressed: onPlayed),
                    UiButton.secondary(
                      icon: Icons.edit_outlined,
                      label: localization.editButton,
                      onPressed: () => NoteEditingConfigWidget.show(
                        context,
                        bookId: note.bookId,
                        sentence: note.sentence,
                        id: note.id,
                      ),
                    ),
                    UiButton.secondary(
                      icon: Icons.delete_outline,
                      label: localization.deleteButton,
                      onPressed: () => unawaited(NoteDeletionConfigWidget.show(context, note.id)),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      );
    },
  );
}

/// The chapter, and the sentence of [note] among those around it, once they are read.
class _Passage extends StatelessWidget {
  const _Passage({required this.note, required this.passage});

  final BookNote note;
  final NotePassage? passage;

  /// The number and the title of the chapter, unless the title has the number itself.
  String _chapterOf(BuildContext context) {
    final localization = Localization.of(context);
    final number = localization.chapterNumber(note.chapter);
    return switch (passage?.chapterTitle.trim()) {
      null || '' => number,
      final title when title.toLowerCase().startsWith(number.toLowerCase()) => title,
      final title => localization.noteChapterTitle(note.chapter, title),
    };
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final before = passage?.before ?? '';
    final after = passage?.after ?? '';
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 24,
      children: <Widget>[
        Text(_chapterOf(context), style: TextStyle(fontSize: 15, color: colors.muted)),
        Text.rich(
          TextSpan(
            children: <InlineSpan>[
              if (before.isNotEmpty) TextSpan(text: '$before '),
              TextSpan(
                text: note.quote,
                style: TextStyle(backgroundColor: colors.noteBackground),
              ),
              if (after.isNotEmpty) TextSpan(text: ' $after'),
            ],
          ),
          textDirection: directionOfWords(note.quote),
          style: const TextStyle(
            fontFamily: AppFonts.reading,
            package: AppFonts.package,
            fontSize: 22,
            height: 1.6,
            fontVariations: <FontVariation>[FontVariation('opsz', 22)],
          ),
        ),
      ],
    );
  }
}
