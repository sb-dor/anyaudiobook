import 'package:anyaudiobook/_core/layout/fold_side.dart';
import 'package:anyaudiobook/initialization/widget/dependencies_scope.dart';
import 'package:anyaudiobook/listening/bloc/listening_bloc.dart';
import 'package:anyaudiobook/note_editing/bloc/note_editing_bloc.dart';
import 'package:anyaudiobook/note_editing/widgets/note_editing_sheet.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

/// Only a function of its own, named in this way, can open a route again in a new start of the app.
@pragma('vm:entry-point')
Route<void> _noteEditingRoute(BuildContext context, Object? arguments) {
  final [bookId as int, sentence as int, id as int?, startsWriting as bool] =
      arguments! as List<Object?>;
  final localizations = MaterialLocalizations.of(context);
  return ModalBottomSheetRoute<void>(
    isScrollControlled: true,
    useSafeArea: true,
    // It would close the sheet without a question.
    enableDrag: false,
    anchorPoint: foldAnchorOf(context),
    barrierLabel: localizations.scrimLabel,
    barrierOnTapHint: localizations.scrimOnTapHint(localizations.bottomSheetLabel),
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
    ),
    clipBehavior: Clip.antiAlias,
    builder: (context) => NoteEditingConfigWidget(
      bookId: bookId,
      sentence: sentence,
      id: id,
      startsWriting: startsWriting,
    ),
  );
}

/// Owns the bloc of the note that is written in the sheet. The voice waits as long as the sheet is
/// open.
class NoteEditingConfigWidget extends StatefulWidget {
  const NoteEditingConfigWidget({
    required this.bookId,
    required this.sentence,
    required this.id,
    required this.startsWriting,
    super.key,
  });

  /// Opens the note [id], or without one the note about [sentence] of the book [bookId], or a new one
  /// when it has none. With [startsWriting] the keyboard comes at once.
  ///
  /// The sheet covers the whole app, stays when the window changes its shape, and comes back with
  /// what was typed when Android has ended the app in the background: hence no more than numbers go
  /// into the route.
  static void show(
    BuildContext context, {
    required int bookId,
    required int sentence,
    int? id,
    bool startsWriting = true,
  }) => Navigator.of(context, rootNavigator: true).restorablePush<void>(
    _noteEditingRoute,
    arguments: <Object?>[bookId, sentence, id, startsWriting],
  );

  final int bookId;
  final int sentence;
  final int? id;
  final bool startsWriting;

  @override
  State<NoteEditingConfigWidget> createState() => _NoteEditingConfigWidgetState();
}

class _NoteEditingConfigWidgetState extends State<NoteEditingConfigWidget> {
  late final NoteEditingBloc _bloc;
  late final ListeningBloc _listening;

  @override
  void initState() {
    super.initState();
    final dependencies = DependenciesScope.of(context);
    _bloc = NoteEditingBloc(
      repository: dependencies.noteEditingRepository,
      bookId: widget.bookId,
      sentence: widget.sentence,
      id: widget.id,
    )..add(const NoteEditingEvent.load());
    _listening = dependencies.listeningBloc..add(const ListeningEvent.waitForWriting());
  }

  @override
  void dispose() {
    // Closed with the whole app.
    if (!_listening.isClosed) _listening.add(const ListeningEvent.written());
    _bloc.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => BlocProvider.value(
    value: _bloc,
    child: NoteEditingSheet(
      bookId: widget.bookId,
      isSaved: widget.id != null,
      startsWriting: widget.startsWriting,
    ),
  );
}
