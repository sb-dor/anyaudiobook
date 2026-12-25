import 'dart:math' as math;

import 'package:anyaudiobook/listening/widgets/chapter_time_bar.dart';
import 'package:anyaudiobook/listening/widgets/listening_surface.dart';
import 'package:anyaudiobook/listening/widgets/listening_tools.dart';
import 'package:anyaudiobook/listening/widgets/sentence_controls.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ui/ui.dart' show AppColorsContext;

/// The time, the buttons and the tools along the bottom.
class ListeningBottomPanel extends StatelessWidget {
  const ListeningBottomPanel({required this.roomy, required this.wide, super.key});

  /// Whether the window is high enough for the full space around things.
  final bool roomy;

  /// Whether it is wide as well, and the buttons are large.
  final bool wide;

  @override
  Widget build(BuildContext context) {
    final inset = MediaQuery.paddingOf(context);
    final (sides, top, bottom) = switch ((wide, roomy)) {
      (true, _) => (40.0, 20.0, 36.0),
      (_, true) => (16.0, 14.0, 24.0),
      _ => (12.0, 10.0, 12.0),
    };
    return ListeningSurface(
      border: Border(top: BorderSide(color: context.colors.line)),
      child: Padding(
        padding: EdgeInsets.fromLTRB(
          sides + inset.left,
          top,
          sides + inset.right,
          math.max(bottom, inset.bottom),
        ),
        child: Center(
          heightFactor: 1,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: listeningPanelWidth),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              spacing: switch ((wide, roomy)) {
                (true, _) => 16,
                (_, true) => 12,
                _ => 6,
              },
              children: <Widget>[
                const ChapterTimeBar(),
                SentenceControls(direction: Axis.horizontal, large: wide, compact: !roomy),
                const ListeningTools(direction: Axis.horizontal),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
