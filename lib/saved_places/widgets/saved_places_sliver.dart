import 'package:anyaudiobook/_core/localization/localization.dart';
import 'package:anyaudiobook/listening/widgets/player_icon.dart';
import 'package:anyaudiobook/saved_places/bloc/saved_places_bloc.dart';
import 'package:anyaudiobook/saved_places/models/saved_place.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ui/ui.dart' show AppColorsContext, AppFonts, UiButton;

/// How a saved place looks.
enum SavedPlaceLook {
  /// In a list of its own.
  card,

  /// Under the notes, where there is little room.
  line,
}

/// The saved places of the book in its order, or how to make one. They have no colour of their own.
class SavedPlacesSliver extends StatelessWidget {
  const SavedPlacesSliver({
    required this.look,
    required this.direction,
    required this.onOpened,
    super.key,
  });

  final SavedPlaceLook look;

  /// The direction of the words of the book.
  final TextDirection direction;

  /// Called with the place that was tapped.
  final ValueChanged<SavedPlace> onOpened;

  @override
  Widget build(BuildContext context) => BlocBuilder<SavedPlacesBloc, SavedPlacesState>(
    buildWhen: (previous, state) =>
        previous.data.places != state.data.places || previous.data.error != state.data.error,
    builder: (context, state) => switch (state.data.places) {
      null when state.data.error != null => const SliverToBoxAdapter(child: _NotRead()),
      null => const SliverToBoxAdapter(),
      [] => const SliverToBoxAdapter(child: _HowToSave()),
      final places => SliverList.separated(
        itemCount: places.length,
        separatorBuilder: (_, _) => SizedBox(height: look == SavedPlaceLook.card ? 10 : 2),
        itemBuilder: (context, index) {
          final place = places[index];
          void open() => onOpened(place);
          return switch (look) {
            SavedPlaceLook.card => _PlaceCard(place: place, direction: direction, onTap: open),
            SavedPlaceLook.line => _PlaceLine(place: place, direction: direction, onTap: open),
          };
        },
      ),
    },
  );
}

class _PlaceCard extends StatelessWidget {
  const _PlaceCard({required this.place, required this.direction, required this.onTap});

  final SavedPlace place;
  final TextDirection direction;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return MergeSemantics(
      child: Semantics(
        button: true,
        child: Material(
          color: colors.surface,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
            side: BorderSide(color: colors.line),
          ),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: onTap,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: 14,
                children: <Widget>[
                  PlayerIcon(PlayerIcons.place, size: 22, color: colors.ink),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      spacing: 4,
                      children: <Widget>[
                        Text(
                          place.quote,
                          textDirection: direction,
                          maxLines: 5,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontFamily: AppFonts.reading,
                            package: AppFonts.package,
                            fontSize: 16,
                            height: 1.5,
                            fontVariations: <FontVariation>[FontVariation('opsz', 16)],
                          ),
                        ),
                        _ChapterOf(place),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _PlaceLine extends StatelessWidget {
  const _PlaceLine({required this.place, required this.direction, required this.onTap});

  final SavedPlace place;
  final TextDirection direction;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final muted = context.colors.muted;
    return MergeSemantics(
      child: Semantics(
        button: true,
        child: Material(
          type: MaterialType.transparency,
          child: InkWell(
            onTap: onTap,
            borderRadius: BorderRadius.circular(12),
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 48),
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 6),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: 10,
                  children: <Widget>[
                    PlayerIcon(PlayerIcons.place, size: 20, color: muted),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        spacing: 2,
                        children: <Widget>[
                          Text(
                            place.quote,
                            textDirection: direction,
                            maxLines: 3,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(fontSize: 14, height: 1.4, color: muted),
                          ),
                          _ChapterOf(place),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _ChapterOf extends StatelessWidget {
  const _ChapterOf(this.place);

  final SavedPlace place;

  @override
  Widget build(BuildContext context) => Text(
    Localization.of(context).savedPlaceChapter(place.chapter),
    style: TextStyle(fontSize: 13, height: 1.4, color: context.colors.muted),
  );
}

class _HowToSave extends StatelessWidget {
  const _HowToSave();

  @override
  Widget build(BuildContext context) => Text(
    Localization.of(context).savedPlacesEmpty,
    style: TextStyle(fontSize: 15, height: 1.45, color: context.colors.muted),
  );
}

class _NotRead extends StatelessWidget {
  const _NotRead();

  @override
  Widget build(BuildContext context) {
    final localization = Localization.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 12,
      children: <Widget>[
        Semantics(
          liveRegion: true,
          child: Text(
            localization.somethingWentWrong,
            style: TextStyle(fontSize: 15, height: 1.45, color: context.colors.muted),
          ),
        ),
        UiButton.secondary(
          label: localization.tryAgainButton,
          onPressed: () => context.read<SavedPlacesBloc>().add(const SavedPlacesEvent.load()),
        ),
      ],
    );
  }
}
