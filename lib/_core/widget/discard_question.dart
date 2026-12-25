import 'package:anyaudiobook/_core/layout/fold_side.dart';
import 'package:anyaudiobook/_core/localization/localization.dart';
import 'package:material_ui/material_ui.dart';

/// Asks whether to leave what is not saved behind: [title] is the question, [keep] the button that goes
/// back to it. Gives `true` for a yes.
Future<bool> askToDiscard(
  BuildContext context, {
  required String title,
  required String keep,
}) async {
  final discard = await showDialog<bool>(
    context: context,
    anchorPoint: foldAnchorOf(context),
    builder: (context) => AlertDialog(
      insetPadding: dialogInsetsOf(context),
      title: Text(title),
      scrollable: true,
      actions: <Widget>[
        TextButton(onPressed: () => Navigator.pop(context, false), child: Text(keep)),
        TextButton(
          onPressed: () => Navigator.pop(context, true),
          child: Text(Localization.of(context).discardButton),
        ),
      ],
    ),
  );
  return discard ?? false;
}
