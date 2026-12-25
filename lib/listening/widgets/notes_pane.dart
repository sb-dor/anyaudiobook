import 'package:anyaudiobook/_core/localization/localization.dart';
import 'package:anyaudiobook/saved_places/widgets/saved_places_sliver.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ui/ui.dart' show AppColorsContext;

/// The notes in the chapter that is read, and under them the saved places of the book. It fills the
/// room it gets.
class NotesPane extends StatelessWidget {
  const NotesPane({
    required this.onPlaceOpened,
    this.padding = const EdgeInsets.fromLTRB(24, 0, 24, 20),
    super.key,
  });

  /// Called with the sentence of the saved place that was tapped.
  final ValueChanged<int> onPlaceOpened;

  final EdgeInsets padding;

  @override
  Widget build(BuildContext context) => CustomScrollView(
    slivers: <Widget>[
      SliverPadding(
        padding: padding.copyWith(bottom: 14),
        sliver: SliverToBoxAdapter(
          child: Text(
            Localization.of(context).listeningNoNotes,
            style: TextStyle(fontSize: 15, height: 1.45, color: context.colors.muted),
          ),
        ),
      ),
      SliverPadding(
        padding: padding.copyWith(top: 0),
        sliver: SavedPlacesSliver(
          look: SavedPlaceLook.line,
          onOpened: (place) => onPlaceOpened(place.sentence),
        ),
      ),
    ],
  );
}
