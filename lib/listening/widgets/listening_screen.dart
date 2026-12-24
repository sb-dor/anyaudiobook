import 'package:anyaudiobook/_core/localization/localization.dart';
import 'package:anyaudiobook/_core/navigation/app_navigator.dart';
import 'package:anyaudiobook/initialization/widget/dependencies_scope.dart';
import 'package:anyaudiobook/listening/bloc/listening_bloc.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ui/ui.dart' show AppColorsContext, UiButton;

/// Where the player will be: opens the book [bookId], and for now has one button.
class ListeningScreen extends StatefulWidget {
  const ListeningScreen({required this.bookId, this.play = false, super.key});

  final int bookId;

  /// Whether the book is read at once.
  final bool play;

  @override
  State<ListeningScreen> createState() => _ListeningScreenState();
}

class _ListeningScreenState extends State<ListeningScreen> {
  late final ListeningBloc _bloc;

  @override
  void initState() {
    super.initState();
    _bloc = DependenciesScope.of(context).listeningBloc
      ..add(ListeningEvent.open(widget.bookId, play: widget.play));
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    // On one side of a fold that separates the screen.
    body: DisplayFeatureSubScreen(
      child: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Align(
              alignment: Alignment.centerLeft,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                child: UiButton.icon(
                  icon: Icons.arrow_back,
                  label: Localization.of(context).backButton,
                  onPressed: () => AppNavigator.pop(context),
                ),
              ),
            ),
            Expanded(
              child: Center(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(24),
                  child: BlocBuilder<ListeningBloc, ListeningState>(
                    bloc: _bloc,
                    builder: (context, state) => _Player(
                      state: state,
                      onOpen: () => _bloc.add(ListeningEvent.open(widget.bookId, play: true)),
                      onPlay: () => _bloc.add(const ListeningEvent.play()),
                      onPause: () => _bloc.add(const ListeningEvent.pause()),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    ),
  );
}

class _Player extends StatelessWidget {
  const _Player({
    required this.state,
    required this.onOpen,
    required this.onPlay,
    required this.onPause,
  });

  final ListeningState state;
  final VoidCallback onOpen;
  final VoidCallback onPlay;
  final VoidCallback onPause;

  @override
  Widget build(BuildContext context) {
    final localization = Localization.of(context);
    final data = state.data;
    final book = data.book;
    final opening = state is Listening$ProcessingState;
    return Column(
      mainAxisSize: MainAxisSize.min,
      spacing: 20,
      children: <Widget>[
        Text(
          book?.title ?? (opening ? '' : localization.somethingWentWrong),
          textAlign: TextAlign.center,
          style: TextStyle(fontSize: 17, color: context.colors.muted),
        ),
        UiButton.primary(
          label: data.isPlaying ? localization.listeningPause : localization.listeningPlay,
          icon: data.isPlaying ? Icons.pause : Icons.play_arrow,
          onPressed: opening || !data.hasVoices
              ? null
              : switch (book) {
                  null => onOpen,
                  _ when data.isPlaying => onPause,
                  _ => onPlay,
                },
        ),
      ],
    );
  }
}
