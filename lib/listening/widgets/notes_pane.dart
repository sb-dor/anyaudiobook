import 'package:anyaudiobook/_core/localization/localization.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ui/ui.dart' show AppColorsContext;

/// The notes in the chapter that is read. It fills the room it gets.
class NotesPane extends StatelessWidget {
  const NotesPane({this.padding = const EdgeInsets.fromLTRB(24, 0, 24, 20), super.key});

  final EdgeInsets padding;

  @override
  Widget build(BuildContext context) => SingleChildScrollView(
    padding: padding,
    child: Align(
      alignment: Alignment.topLeft,
      child: Text(
        Localization.of(context).listeningNoNotes,
        style: TextStyle(fontSize: 15, height: 1.45, color: context.colors.muted),
      ),
    ),
  );
}
