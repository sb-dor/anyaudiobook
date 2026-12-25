import 'package:anyaudiobook/initialization/widget/dependencies_scope.dart';
import 'package:anyaudiobook/saved_places/bloc/saved_places_bloc.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// Owns the saved places of the book [bookId] for the page of the player.
class SavedPlacesConfigWidget extends StatefulWidget {
  const SavedPlacesConfigWidget({required this.bookId, required this.child, super.key});

  final int bookId;
  final Widget child;

  @override
  State<SavedPlacesConfigWidget> createState() => _SavedPlacesConfigWidgetState();
}

class _SavedPlacesConfigWidgetState extends State<SavedPlacesConfigWidget> {
  late final SavedPlacesBloc _bloc;

  @override
  void initState() {
    super.initState();
    _bloc = SavedPlacesBloc(
      repository: DependenciesScope.of(context).savedPlacesRepository,
      bookId: widget.bookId,
    )..add(const SavedPlacesEvent.load());
  }

  @override
  void dispose() {
    _bloc.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => BlocProvider.value(value: _bloc, child: widget.child);
}
