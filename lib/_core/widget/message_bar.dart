import 'package:anyaudiobook/_core/layout/listening_layout.dart';
import 'package:material_ui/material_ui.dart';

/// Left of the words of a SnackBar, and as much again between them and a fold.
const double _margin = 24;

/// Shows [text] at the bottom of the window for a while.
void showMessage(BuildContext context, String text) =>
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: _Message(text)));

/// The words of a message. They end before a fold that runs down.
class _Message extends StatelessWidget {
  const _Message(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => switch (context.listeningLayout.fold) {
    final Rect fold when fold.height > fold.width => Align(
      alignment: Alignment.centerLeft,
      heightFactor: 1,
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxWidth: fold.left - MediaQuery.paddingOf(context).left - 2 * _margin,
        ),
        child: Text(text),
      ),
    ),
    _ => Text(text),
  };
}
