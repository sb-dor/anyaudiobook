import 'package:flutter/widgets.dart';

/// The title of a column beside the text, or of a part of one.
class PaneTitle extends StatelessWidget {
  const PaneTitle(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) => Semantics(
    header: true,
    child: Text(
      text,
      // Any larger, the longest word does not fit in the narrowest half of a folded window.
      textScaler: MediaQuery.textScalerOf(context).clamp(maxScaleFactor: 1.35),
      style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w700),
    ),
  );
}
