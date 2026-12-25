import 'package:anyaudiobook/initialization/widget/dependencies_scope.dart';
import 'package:anyaudiobook/notes/bloc/note_passage_bloc.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// Owns what stands around [sentence] in the book [bookId], for [child]. Another sentence needs
/// another key.
class NotePassageConfigWidget extends StatefulWidget {
  const NotePassageConfigWidget({
    required this.bookId,
    required this.sentence,
    required this.child,
    super.key,
  });

  final int bookId;
  final int sentence;
  final Widget child;

  @override
  State<NotePassageConfigWidget> createState() => _NotePassageConfigWidgetState();
}

class _NotePassageConfigWidgetState extends State<NotePassageConfigWidget> {
  late final NotePassageBloc _bloc;

  @override
  void initState() {
    super.initState();
    _bloc = NotePassageBloc(
      repository: DependenciesScope.of(context).notesRepository,
      bookId: widget.bookId,
      sentence: widget.sentence,
    )..add(const NotePassageEvent.load());
  }

  @override
  void dispose() {
    _bloc.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => BlocProvider.value(value: _bloc, child: widget.child);
}
