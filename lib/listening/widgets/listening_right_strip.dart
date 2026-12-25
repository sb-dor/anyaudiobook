import 'dart:math' as math;

import 'package:anyaudiobook/_core/layout/listening_layout.dart';
import 'package:anyaudiobook/listening/widgets/listening_surface.dart';
import 'package:anyaudiobook/listening/widgets/listening_tools.dart';
import 'package:anyaudiobook/listening/widgets/sentence_controls.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ui/ui.dart' show AppColorsContext;

/// Where the buttons start in an inset they share with the system. The folding iPhone's camera, clock
/// and Wi-Fi sign end 157 below the top when it is closed and 105 when it is open, and no inset tells
/// of them.
const double _belowClock = 164;

/// The buttons one above another at the right edge, with the tools beside them in a low window. In a
/// higher one only what marks the text stands under them; the other tools are elsewhere.
class ListeningRightStrip extends StatelessWidget {
  const ListeningRightStrip({required this.low, this.hasTools = true, super.key});

  /// Its width without the tools in a window with this [inset] at the right.
  static double widthWithoutTools({required bool low, required double inset}) => switch (low) {
    true => 12 + 76 + math.max(16, inset),
    false when tabsShareInset(inset) => math.max(92, inset),
    false => 92 + inset,
  };

  /// Whether the window is too low for the usual buttons.
  final bool low;

  /// Whether the tools stand beside the buttons of a [low] strip, and not elsewhere.
  final bool hasTools;

  @override
  Widget build(BuildContext context) {
    final inset = MediaQuery.paddingOf(context);
    // An inset wide enough to stand in is the folding iPhone's: see [tabsShareInset].
    final shared = !low && tabsShareInset(inset.right);
    final side = shared ? 0.0 : inset.right;
    final padding = low
        ? EdgeInsets.fromLTRB(
            12,
            math.max(8, inset.top),
            math.max(16, side),
            math.max(8, inset.bottom),
          )
        : EdgeInsets.fromLTRB(
            8,
            math.max(shared ? _belowClock : 76, inset.top),
            8 + side,
            math.max(16, inset.bottom),
          );
    return ListeningSurface(
      border: Border(left: BorderSide(color: context.colors.line)),
      child: SizedBox(
        width: shared ? math.max(92, inset.right) : null,
        // Scrolls in a window too low for it.
        child: LayoutBuilder(
          builder: (context, constraints) => SingleChildScrollView(
            padding: padding,
            child: ConstrainedBox(
              constraints: BoxConstraints(
                minHeight: math.max(0, constraints.maxHeight - padding.vertical),
              ),
              child: low
                  ? Row(
                      mainAxisSize: MainAxisSize.min,
                      spacing: 12,
                      children: <Widget>[
                        if (hasTools) const ListeningTools(direction: Axis.vertical),
                        const SentenceControls(
                          direction: Axis.vertical,
                          size: ControlsSize.compact,
                        ),
                      ],
                    )
                  : const Column(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      spacing: 8,
                      children: <Widget>[
                        SentenceControls(direction: Axis.vertical),
                        ListeningTools(direction: Axis.vertical, shown: ToolsShown.marks),
                      ],
                    ),
            ),
          ),
        ),
      ),
    );
  }
}
