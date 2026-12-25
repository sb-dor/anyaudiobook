import 'package:anyaudiobook/_core/localization/localization.dart';
import 'package:anyaudiobook/listening/bloc/listening_bloc.dart';
import 'package:anyaudiobook/listening/models/listening_book.dart';
import 'package:anyaudiobook/listening/widgets/chapters_pane.dart';
import 'package:anyaudiobook/listening/widgets/listening_sheet.dart';
import 'package:anyaudiobook/listening/widgets/text_direction_of.dart';
import 'package:anyaudiobook/saved_places/bloc/saved_places_bloc.dart';
import 'package:anyaudiobook/saved_places/widgets/saved_places_sliver.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ui/ui.dart' show SegmentedSwitch;

enum _Contents { chapters, savedPlaces }

/// Shows the chapters and the saved places of [book]. A tap on one closes the sheet and calls
/// [onOpened] with its sentence.
Future<void> showContentsSheet(
  BuildContext context, {
  required ListeningBloc bloc,
  required ListeningBook book,
  required ValueChanged<int> onOpened,
}) {
  final places = context.read<SavedPlacesBloc>();
  return showListeningSheet<void>(
    context,
    builder: (context) => BlocProvider.value(
      value: places,
      child: _ContentsSheet(
        bloc: bloc,
        book: book,
        onOpened: (sentence) {
          Navigator.pop(context);
          onOpened(sentence);
        },
      ),
    ),
  );
}

class _ContentsSheet extends StatefulWidget {
  const _ContentsSheet({required this.bloc, required this.book, required this.onOpened});

  final ListeningBloc bloc;
  final ListeningBook book;
  final ValueChanged<int> onOpened;

  @override
  State<_ContentsSheet> createState() => _ContentsSheetState();
}

class _ContentsSheetState extends State<_ContentsSheet> {
  _Contents _shown = _Contents.chapters;

  @override
  Widget build(BuildContext context) {
    final localization = Localization.of(context);
    return ListeningSheet.page(
      header: SegmentedSwitch<_Contents>(
        shrinksLabels: true,
        segments: <_Contents, String>{
          _Contents.chapters: localization.bookChapters,
          _Contents.savedPlaces: localization.savedPlaces,
        },
        selected: _shown,
        onChanged: (shown) => setState(() => _shown = shown),
      ),
      child: switch (_shown) {
        _Contents.chapters => ChaptersOfBook(
          bloc: widget.bloc,
          book: widget.book,
          onOpened: widget.onOpened,
          padding: const EdgeInsets.fromLTRB(12, 0, 12, 24),
        ),
        _Contents.savedPlaces => CustomScrollView(
          slivers: <Widget>[
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(24, 4, 24, 24),
              sliver: SavedPlacesSliver(
                look: SavedPlaceLook.card,
                direction: textDirectionOf(widget.book),
                onOpened: (place) => widget.onOpened(place.sentence),
              ),
            ),
          ],
        ),
      },
    );
  }
}

/// The chapters of [book], with the one that the voice of [bloc] is in marked.
class ChaptersOfBook extends StatelessWidget {
  const ChaptersOfBook({
    required this.bloc,
    required this.book,
    required this.onOpened,
    required this.padding,
    super.key,
  });

  final ListeningBloc bloc;
  final ListeningBook book;

  /// Called with the first sentence of the chapter that was tapped.
  final ValueChanged<int> onOpened;

  final EdgeInsets padding;

  @override
  Widget build(BuildContext context) => BlocSelector<ListeningBloc, ListeningState, int>(
    bloc: bloc,
    selector: (state) => book.chapterOf(state.data.sentence),
    builder: (context, chapter) => ChaptersPane(
      chapters: book.chapters,
      current: chapter,
      padding: padding,
      onOpened: (chapter) => onOpened(chapter.firstSentence),
    ),
  );
}
