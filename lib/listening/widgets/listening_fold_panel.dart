import 'dart:math' as math;

import 'package:anyaudiobook/listening/widgets/chapter_time_bar.dart';
import 'package:anyaudiobook/listening/widgets/listening_bottom_panel.dart';
import 'package:anyaudiobook/listening/widgets/listening_surface.dart';
import 'package:anyaudiobook/listening/widgets/listening_tools.dart';
import 'package:anyaudiobook/listening/widgets/sentence_controls.dart';
import 'package:material_ui/material_ui.dart';

typedef _Look = ({double sides, double top, double bottom, ControlsSize controls});

/// The time, the buttons and the tools spread over all the room below a fold.
class ListeningFoldPanel extends StatelessWidget {
  const ListeningFoldPanel({super.key});

  static _Look _lookIn(Size room) => switch (room) {
    Size(width: >= 600, height: >= 400) => (
      sides: 40,
      top: 56,
      bottom: 32,
      controls: ControlsSize.huge,
    ),
    Size(height: >= 320) => (sides: 16, top: 48, bottom: 28, controls: ControlsSize.large),
    _ => (sides: 16, top: 10, bottom: 10, controls: ControlsSize.compact),
  };

  @override
  Widget build(BuildContext context) {
    final inset = MediaQuery.paddingOf(context);
    return ListeningSurface(
      child: LayoutBuilder(
        builder: (context, constraints) {
          final (:sides, :top, :bottom, :controls) = _lookIn(constraints.biggest);
          final padding = EdgeInsets.fromLTRB(
            sides + inset.left,
            top,
            sides + inset.right,
            math.max(bottom, inset.bottom),
          );
          // Scrolls below a fold that leaves too little room.
          return SingleChildScrollView(
            padding: padding,
            child: Center(
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  minHeight: math.max(0, constraints.maxHeight - padding.vertical),
                  maxWidth: listeningPanelWidth,
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  spacing: 6,
                  children: <Widget>[
                    const ChapterTimeBar(),
                    SentenceControls(direction: Axis.horizontal, size: controls),
                    const ListeningTools(direction: Axis.horizontal),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
