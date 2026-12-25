import 'package:anyaudiobook/initialization/widget/dependencies_scope.dart';
import 'package:anyaudiobook/listening/bloc/listening_bloc.dart';
import 'package:anyaudiobook/listening/widgets/listening_screen.dart';
import 'package:anyaudiobook/notes/widgets/notes_config_widget.dart';
import 'package:anyaudiobook/saved_places/widgets/saved_places_config_widget.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// Opens the book [bookId] for the player. The listening itself is the app's: it goes on when the
/// page is left.
class ListeningConfigWidget extends StatefulWidget {
  const ListeningConfigWidget({required this.bookId, this.sentence, this.play = false, super.key});

  final int bookId;

  /// Where the voice begins; `null` at the place where it was.
  final int? sentence;

  /// Whether the book is read at once.
  final bool play;

  @override
  State<ListeningConfigWidget> createState() => _ListeningConfigWidgetState();
}

class _ListeningConfigWidgetState extends State<ListeningConfigWidget> {
  late final ListeningBloc _bloc;
  bool _failed = false;

  @override
  void initState() {
    super.initState();
    _bloc = DependenciesScope.of(context).listeningBloc;
    _open();
  }

  void _open() =>
      _bloc.add(ListeningEvent.open(widget.bookId, sentence: widget.sentence, play: widget.play));

  @override
  Widget build(BuildContext context) => BlocListener<ListeningBloc, ListeningState>(
    bloc: _bloc,
    // The failure is one state of several: it is remembered until the next attempt.
    listenWhen: (_, state) => state is Listening$ErrorState || state is Listening$ProcessingState,
    listener: (_, state) => setState(() => _failed = state is Listening$ErrorState),
    child: SavedPlacesConfigWidget(
      bookId: widget.bookId,
      child: NotesConfigWidget(
        bookId: widget.bookId,
        child: ListeningScreen(
          bloc: _bloc,
          bookId: widget.bookId,
          failed: _failed,
          onTryAgain: _open,
        ),
      ),
    ),
  );
}
