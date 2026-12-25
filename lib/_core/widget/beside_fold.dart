import 'package:anyaudiobook/_core/layout/fold_side.dart';
import 'package:anyaudiobook/_core/layout/listening_layout.dart';
import 'package:material_ui/material_ui.dart';

/// A page that covers the tabs, on one side of a fold that separates the screen. Without one, or
/// over a flat fold without a gap, it has all of the window.
class PageSide extends StatelessWidget {
  const PageSide({required this.child, super.key});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final side = pageSideOf(context);
    return DisplayFeatureSubScreen(
      anchorPoint: side?.center,
      child: Builder(
        // What is measured by the window is to be measured by the side.
        builder: (context) => MediaQuery(
          data: MediaQuery.of(context).copyWith(size: side?.size),
          child: child,
        ),
      ),
    );
  }
}

/// A tab's page that does not divide, on one side of a fold that runs down. Without one it has all
/// of the width.
class BesideFold extends StatelessWidget {
  const BesideFold({required this.child, this.prefersRight = false, this.heightFactor, super.key});

  final Widget child;

  /// Whether it stands at the right wherever there is room, by the buttons of the player.
  final bool prefersRight;

  /// As that of [Align]: 1 for what is as high as its content.
  final double? heightFactor;

  @override
  Widget build(BuildContext context) => switch (context.listeningLayout.fold) {
    final Rect fold when fold.height > fold.width => LayoutBuilder(
      builder: (context, constraints) {
        final left = leftHalfWidthOf(context);
        final right = constraints.maxWidth - left - fold.width;
        final textScaler = MediaQuery.textScalerOf(context);
        final first = prefersRight
            ? right < left && !fitsBesideFold(right, textScaler)
            : standsLeft(left: left, right: right, textScaler: textScaler);
        return Align(
          heightFactor: heightFactor,
          alignment: first ? Alignment.centerLeft : Alignment.centerRight,
          child: SizedBox(width: first ? left : right, child: child),
        );
      },
    ),
    _ => child,
  };
}
