import 'package:anyaudiobook/_core/layout/fold_side.dart';
import 'package:anyaudiobook/initialization/widget/dependencies_scope.dart';
import 'package:anyaudiobook/note_deletion/bloc/note_deletion_bloc.dart';
import 'package:anyaudiobook/note_deletion/widgets/note_deletion_dialog.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

/// Owns the bloc of the question before the note [noteId] is deleted.
class NoteDeletionConfigWidget extends StatefulWidget {
  const NoteDeletionConfigWidget({required this.noteId, super.key});

  /// Asks whether to delete the note [noteId], and deletes it on a yes. Gives `true` when it is gone.
  static Future<bool> show(BuildContext context, int noteId) async =>
      await showDialog<bool>(
        context: context,
        anchorPoint: foldAnchorOf(context),
        builder: (context) => NoteDeletionConfigWidget(noteId: noteId),
      ) ??
      false;

  final int noteId;

  @override
  State<NoteDeletionConfigWidget> createState() => _NoteDeletionConfigWidgetState();
}

class _NoteDeletionConfigWidgetState extends State<NoteDeletionConfigWidget> {
  late final NoteDeletionBloc _bloc;

  @override
  void initState() {
    super.initState();
    _bloc = NoteDeletionBloc(
      repository: DependenciesScope.of(context).noteDeletionRepository,
      noteId: widget.noteId,
    );
  }

  @override
  void dispose() {
    _bloc.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) =>
      BlocProvider.value(value: _bloc, child: const NoteDeletionDialog());
}
