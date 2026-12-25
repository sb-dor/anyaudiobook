import 'dart:math' as math;

import 'package:anyaudiobook/_core/layout/listening_layout.dart';
import 'package:anyaudiobook/listening/widgets/listening_surface.dart';
import 'package:anyaudiobook/listening/widgets/listening_tools.dart';
import 'package:anyaudiobook/listening/widgets/sentence_controls.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ui/ui.dart' show AppColorsContext;

/// The buttons one above another at the right edge, with the tools beside them in a low window.
class ListeningRightStrip extends StatelessWidget {
  const ListeningRightStrip({required this.low, super.key});

  /// Whether the window is too low for the tools to stand elsewhere: they are beside the buttons.
  final bool low;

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
        : EdgeInsets.fromLTRB(8, math.max(76, inset.top), 8 + side, math.max(16, inset.bottom));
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
                  ? const Row(
                      mainAxisSize: MainAxisSize.min,
                      spacing: 12,
                      children: <Widget>[
                        ListeningTools(direction: Axis.vertical),
                        SentenceControls(direction: Axis.vertical, compact: true),
                      ],
                    )
                  : const Align(
                      alignment: Alignment.topCenter,
                      widthFactor: 1,
                      child: SentenceControls(direction: Axis.vertical),
                    ),
            ),
          ),
        ),
      ),
    );
  }
}
