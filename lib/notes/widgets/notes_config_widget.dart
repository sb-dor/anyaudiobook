import 'package:anyaudiobook/initialization/widget/dependencies_scope.dart';
import 'package:anyaudiobook/notes/bloc/notes_bloc.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// Owns the notes of the book [bookId], or without one those of all books, for [child].
class NotesConfigWidget extends StatefulWidget {
  const NotesConfigWidget({required this.child, this.bookId, super.key});

  final int? bookId;
  final Widget child;

  @override
  State<NotesConfigWidget> createState() => _NotesConfigWidgetState();
}

class _NotesConfigWidgetState extends State<NotesConfigWidget> {
  late final NotesBloc _bloc;

  @override
  void initState() {
    super.initState();
    _bloc = NotesBloc(
      repository: DependenciesScope.of(context).notesRepository,
      bookId: widget.bookId,
    )..add(const NotesEvent.load());
  }

  @override
  void dispose() {
    _bloc.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => BlocProvider.value(value: _bloc, child: widget.child);
}
