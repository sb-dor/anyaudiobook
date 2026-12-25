import 'package:anyaudiobook/_core/layout/fold_side.dart';
import 'package:anyaudiobook/_core/layout/listening_layout.dart';
import 'package:material_ui/material_ui.dart';

/// At each side of the words of a SnackBar, and as much again between them and a fold.
const double _margin = 24;

/// Shows [text] at the bottom of the window for a while.
void showMessage(BuildContext context, String text) =>
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: _Message(text)));

/// The words of a message. They stand on one side of a fold that runs down.
class _Message extends StatelessWidget {
  const _Message(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    final fold = context.listeningLayout.fold;
    final side = pageSideOf(context);
    if (fold == null || side == null || fold.width > fold.height) return Text(text);
    final inset = MediaQuery.paddingOf(context);
    final first = side.left == 0;
    return Align(
      alignment: first ? Alignment.centerLeft : Alignment.centerRight,
      heightFactor: 1,
      child: SizedBox(
        width: side.width - (first ? inset.left : inset.right) - 2 * _margin,
        child: Text(text),
      ),
    );
  }
}
