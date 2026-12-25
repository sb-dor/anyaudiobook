import 'package:anyaudiobook/_core/layout/fold_side.dart';
import 'package:anyaudiobook/_core/localization/localization.dart';
import 'package:anyaudiobook/note_deletion/bloc/note_deletion_bloc.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

/// Asks before a note is deleted; says when it could not be. Closes with `true` once it is gone.
class NoteDeletionDialog extends StatelessWidget {
  const NoteDeletionDialog({super.key});

  @override
  Widget build(BuildContext context) => BlocConsumer<NoteDeletionBloc, NoteDeletionState>(
    listenWhen: (previous, state) => !previous.data.deleted && state.data.deleted,
    listener: (context, state) => Navigator.pop(context, true),
    builder: (context, state) {
      final localization = Localization.of(context);
      final error = Theme.of(context).colorScheme.error;
      final busy = state is NoteDeletion$ProcessingState || state.data.deleted;
      final buttonStyle = TextButton.styleFrom(
        minimumSize: const Size(48, 48),
        visualDensity: VisualDensity.standard,
      );
      return PopScope(
        canPop: !busy,
        child: AlertDialog(
          insetPadding: dialogInsetsOf(context),
          title: Text(localization.noteDeleteQuestion),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 12,
            children: <Widget>[
              Flexible(child: SingleChildScrollView(child: Text(localization.noteDeleteText))),
              // Outside what scrolls, by the buttons.
              if (state.data.failed)
                Semantics(
                  liveRegion: true,
                  child: Text(localization.noteNotDeleted, style: TextStyle(color: error)),
                ),
            ],
          ),
          actions: <Widget>[
            TextButton(
              style: buttonStyle,
              onPressed: busy ? null : () => Navigator.pop(context, false),
              child: Text(localization.cancelButton),
            ),
            TextButton(
              style: buttonStyle.copyWith(
                foregroundColor: WidgetStateProperty.resolveWith(
                  (states) => states.contains(WidgetState.disabled) ? null : error,
                ),
              ),
              onPressed: busy
                  ? null
                  : () => context.read<NoteDeletionBloc>().add(const NoteDeletionEvent.delete()),
              child: Text(localization.deleteButton),
            ),
          ],
        ),
      );
    },
  );
}
