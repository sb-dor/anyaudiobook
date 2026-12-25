import 'package:anyaudiobook/_core/localization/localization.dart';
import 'package:anyaudiobook/listening/widgets/pane_title.dart';
import 'package:anyaudiobook/saved_places/widgets/saved_places_sliver.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ui/ui.dart' show AppColorsContext;

/// The notes in the chapter that is read, and under them the saved places of the whole book, with a
/// title of their own. It fills the room it gets.
class NotesPane extends StatelessWidget {
  const NotesPane({
    required this.textDirection,
    required this.onPlaceOpened,
    this.padding = const EdgeInsets.fromLTRB(24, 0, 24, 20),
    super.key,
  });

  /// The direction of the words of the book.
  final TextDirection textDirection;

  /// Called with the sentence of the saved place that was tapped.
  final ValueChanged<int> onPlaceOpened;

  final EdgeInsets padding;

  @override
  Widget build(BuildContext context) {
    final localization = Localization.of(context);
    return CustomScrollView(
      slivers: <Widget>[
        SliverPadding(
          padding: padding.copyWith(bottom: 24),
          sliver: SliverToBoxAdapter(
            child: Text(
              localization.listeningNoNotes,
              style: TextStyle(fontSize: 15, height: 1.45, color: context.colors.muted),
            ),
          ),
        ),
        // Also over an empty list: it says what the words under it are about.
        SliverPadding(
          padding: padding.copyWith(top: 0, bottom: 10),
          sliver: SliverToBoxAdapter(child: PaneTitle(localization.savedPlacesInBook)),
        ),
        SliverPadding(
          padding: padding.copyWith(top: 0),
          sliver: SavedPlacesSliver(
            look: SavedPlaceLook.line,
            direction: textDirection,
            onOpened: (place) => onPlaceOpened(place.sentence),
          ),
        ),
      ],
    );
  }
}
