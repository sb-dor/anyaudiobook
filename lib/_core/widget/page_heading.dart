import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

const double _size = 28;

/// The longest words of these headings, in units of the font size, with what is left beside them.
const double _longestWord = 8;
const double _margins = 48;

/// The heading of a page that covers the tabs. In a narrow window large text makes it grow less, so
/// that its longest word is not broken.
class PageHeading extends StatelessWidget {
  const PageHeading(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) {
    final room = MediaQuery.sizeOf(context).width - _margins;
    // By the window and not by a LayoutBuilder: these pages ask for the height before the layout.
    final fits = room / _longestWord / MediaQuery.textScalerOf(context).scale(1);
    return Semantics(
      header: true,
      child: Text(
        text,
        style: TextStyle(
          fontSize: math.min(_size, fits),
          height: 1.18,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}
