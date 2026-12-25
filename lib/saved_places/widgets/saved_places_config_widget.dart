import 'dart:async';

import 'package:anyaudiobook/initialization/widget/dependencies_scope.dart';
import 'package:anyaudiobook/listening/bloc/listening_bloc.dart';
import 'package:anyaudiobook/saved_places/bloc/saved_places_bloc.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// How long the message that a mark was not changed stays at least: long enough to be noticed and read.
const Duration _timeToRead = Duration(seconds: 8);

/// Owns the saved places of the book [bookId] for the page of the player, and the time of the message
/// that a mark was not changed: it goes once it could be read and the voice is at another sentence than
/// when it came.
class SavedPlacesConfigWidget extends StatefulWidget {
  const SavedPlacesConfigWidget({required this.bookId, required this.child, super.key});

  final int bookId;
  final Widget child;

  @override
  State<SavedPlacesConfigWidget> createState() => _SavedPlacesConfigWidgetState();
}

class _SavedPlacesConfigWidgetState extends State<SavedPlacesConfigWidget> {
  late final SavedPlacesBloc _bloc;
  late final ListeningBloc _listening;

  /// Runs while the message may not go yet.
  Timer? _reading;

  /// The sentence of the voice when the message came.
  int? _toldAt;

  @override
  void initState() {
    super.initState();
    final dependencies = DependenciesScope.of(context);
    _listening = dependencies.listeningBloc;
    _bloc = SavedPlacesBloc(repository: dependencies.savedPlacesRepository, bookId: widget.bookId)
      ..add(const SavedPlacesEvent.load());
  }

  @override
  void dispose() {
    _reading?.cancel();
    _bloc.close();
    super.dispose();
  }

  void _messageChanged(BuildContext context, SavedPlacesState state) {
    _reading?.cancel();
    if (!state.data.notChanged) return;
    _toldAt = _listening.state.data.sentence;
    _reading = Timer(_timeToRead, _dropMessage);
  }

  void _dropMessage() {
    if (!_bloc.state.data.notChanged ||
        (_reading?.isActive ?? false) ||
        _listening.state.data.sentence == _toldAt) {
      return;
    }
    _bloc.add(const SavedPlacesEvent.messageRead());
  }

  @override
  Widget build(BuildContext context) => BlocProvider.value(
    value: _bloc,
    child: MultiBlocListener(
      listeners: <BlocListener<Object?, Object?>>[
        BlocListener<SavedPlacesBloc, SavedPlacesState>(
          bloc: _bloc,
          listenWhen: (previous, state) => previous.data.notChanged != state.data.notChanged,
          listener: _messageChanged,
        ),
        BlocListener<ListeningBloc, ListeningState>(
          bloc: _listening,
          listenWhen: (previous, state) => previous.data.sentence != state.data.sentence,
          listener: (_, _) => _dropMessage(),
        ),
      ],
      child: widget.child,
    ),
  );
}
