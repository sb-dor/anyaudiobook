import 'package:anyaudiobook/_core/localization/localization.dart';
import 'package:anyaudiobook/listening/widgets/text_direction_of.dart';
import 'package:anyaudiobook/notes/models/book_note.dart';
import 'package:anyaudiobook/notes/widgets/note_quote.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ui/ui.dart' show AppColorsContext;

/// A note in a list: the sentence, the listener's text, both cut when they are long, and a button that
/// lets the voice read from there.
class NoteCard extends StatelessWidget {
  const NoteCard({
    required this.note,
    required this.onOpened,
    required this.onPlayed,
    this.isSelected,
    super.key,
  });

  final BookNote note;
  final VoidCallback onOpened;
  final VoidCallback onPlayed;

  /// Whether the note is shown beside the list; `null` where nothing is.
  final bool? isSelected;

  @override
  Widget build(BuildContext context) {
    final localization = Localization.of(context);
    final colors = context.colors;
    final isSelected = this.isSelected ?? false;
    return Material(
      color: colors.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: isSelected ? colors.ink : colors.line, width: isSelected ? 2 : 1),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onOpened,
        // Its words below have the tap: the button beside them is a thing of its own.
        excludeFromSemantics: true,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: 8,
            children: <Widget>[
              MergeSemantics(
                child: Semantics(
                  button: true,
                  selected: this.isSelected,
                  onTap: onOpened,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    spacing: 10,
                    children: <Widget>[
                      NoteQuote(note.quote, maxLines: 5),
                      Text(
                        note.content,
                        textDirection: directionOfWords(note.content),
                        maxLines: 6,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(fontSize: 15, height: 1.45),
                      ),
                    ],
                  ),
                ),
              ),
              // One under the other where both have no room in a row.
              OverflowBar(
                alignment: MainAxisAlignment.spaceBetween,
                spacing: 8,
                children: <Widget>[
                  // Else a list joins it to the heading over the card.
                  Semantics(
                    container: true,
                    child: Text(
                      localization.chapterNumber(note.chapter),
                      style: TextStyle(fontSize: 13, color: colors.muted),
                    ),
                  ),
                  TextButton.icon(
                    onPressed: onPlayed,
                    style: TextButton.styleFrom(
                      minimumSize: const Size(48, 48),
                      padding: const EdgeInsets.symmetric(horizontal: 4),
                      visualDensity: VisualDensity.standard,
                      foregroundColor: colors.ink,
                      iconColor: colors.ink,
                      iconSize: 18,
                      textStyle: Theme.of(context).textTheme.labelLarge
                          ?.copyWith(fontSize: 14, fontWeight: FontWeight.w600, letterSpacing: 0),
                    ),
                    icon: const Icon(Icons.play_arrow_rounded),
                    label: Text(localization.notePlay),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
