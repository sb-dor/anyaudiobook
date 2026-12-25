import 'dart:math' as math;

import 'package:anyaudiobook/listening/widgets/chapter_time_bar.dart';
import 'package:anyaudiobook/listening/widgets/listening_surface.dart';
import 'package:anyaudiobook/listening/widgets/listening_tools.dart';
import 'package:anyaudiobook/listening/widgets/sentence_controls.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ui/ui.dart' show AppColorsContext;

/// What stands on the panel gets no wider, unless the panel is a column between others.
const double listeningPanelWidth = 600;

/// The space around the buttons at the bottom, by where the panel stands.
enum BottomPanelLook {
  /// In a low window.
  low(sides: 12, top: 10, bottom: 12, gap: 6, controls: ControlsSize.compact),

  /// Under the text of a phone.
  phone(sides: 16, top: 14, bottom: 24, gap: 12),

  /// Under the text of a tablet.
  tablet(sides: 40, top: 20, bottom: 36, gap: 16, controls: ControlsSize.large),

  /// Under the pane beside the text.
  pane(sides: 24, top: 16, bottom: 24, gap: 12),

  /// The same in the narrow half of a small window with a fold.
  narrowPane(sides: 8, top: 10, bottom: 12, gap: 6, controls: ControlsSize.compact),

  /// Under the text between two panes.
  column(sides: 32, top: 16, bottom: 24, gap: 12, maxWidth: 500),

  /// The same in a wider window.
  wideColumn(sides: 40, top: 18, bottom: 24, gap: 12, maxWidth: 560);

  const BottomPanelLook({
    required this.sides,
    required this.top,
    required this.bottom,
    required this.gap,
    this.controls = ControlsSize.usual,
    this.maxWidth = listeningPanelWidth,
  });

  final double sides;
  final double top;
  final double bottom;

  /// Between the time, the buttons and the tools.
  final double gap;

  final ControlsSize controls;

  /// Of the time, the buttons and the tools.
  final double maxWidth;
}

/// The time, the buttons and the tools along the bottom. Scrolls when it gets too little height.
class ListeningBottomPanel extends StatelessWidget {
  const ListeningBottomPanel({required this.look, super.key});

  final BottomPanelLook look;

  @override
  Widget build(BuildContext context) {
    final inset = MediaQuery.paddingOf(context);
    return ListeningSurface(
      border: Border(top: BorderSide(color: context.colors.line)),
      child: SingleChildScrollView(
        padding: EdgeInsets.fromLTRB(
          look.sides + inset.left,
          look.top,
          look.sides + inset.right,
          math.max(look.bottom, inset.bottom),
        ),
        child: Center(
          heightFactor: 1,
          child: ConstrainedBox(
            constraints: BoxConstraints(maxWidth: look.maxWidth),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              spacing: look.gap,
              children: <Widget>[
                const ChapterTimeBar(),
                SentenceControls(direction: Axis.horizontal, size: look.controls),
                const ListeningTools(direction: Axis.horizontal),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
