import 'dart:math' as math;

import 'package:flutter/widgets.dart';

const double _size = 17;

/// The width of the longest word of these titles, in units of the font size.
const double _longestWord = 6.9;

/// The title of a column beside the text, or of a part of one. In the narrowest half of a folded
/// window large text makes it grow less, so that its longest word is not broken.
class PaneTitle extends StatelessWidget {
  const PaneTitle(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) => Semantics(
    header: true,
    child: LayoutBuilder(
      builder: (context, constraints) => Text(
        text,
        textScaler: MediaQuery.textScalerOf(context)
            .clamp(maxScaleFactor: math.max(1, constraints.maxWidth / _longestWord / _size)),
        style: const TextStyle(fontSize: _size, fontWeight: FontWeight.w700),
      ),
    ),
  );
}
