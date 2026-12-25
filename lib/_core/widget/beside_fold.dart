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

/// What does not divide, on one side of a fold that runs down. Without one it has all of the width.
class BesideFold extends StatelessWidget {
  BesideFold({
    required Widget child,
    this.prefersRight = false,
    this.leftWidth,
    this.heightFactor,
    super.key,
  }) : builder = ((_, _) => child);

  /// For what depends on the side it stands on.
  const BesideFold.builder({
    required this.builder,
    this.prefersRight = false,
    this.leftWidth,
    this.heightFactor,
    super.key,
  });

  /// Builds what stands there; the side is null without such a fold.
  final Widget Function(BuildContext context, FoldSide? side) builder;

  /// Whether it stands at the right wherever there is room, by the buttons of the player.
  final bool prefersRight;

  /// The width at the left of the fold, for a page that is not one of the tabs.
  final double? leftWidth;

  /// As that of [Align]: 1 for what is as high as its content.
  final double? heightFactor;

  @override
  Widget build(BuildContext context) => switch (context.listeningLayout.fold) {
    final Rect fold when fold.height > fold.width => LayoutBuilder(
      builder: (context, constraints) {
        final left = leftWidth ?? leftHalfWidthOf(context);
        final right = constraints.maxWidth - left - fold.width;
        final textScaler = MediaQuery.textScalerOf(context);
        final first = prefersRight
            ? right < left && !fitsHalf(right, textScaler)
            : standsLeft(left: left, right: right, textScaler: textScaler);
        return Align(
          heightFactor: heightFactor,
          alignment: first ? Alignment.centerLeft : Alignment.centerRight,
          child: SizedBox(
            width: first ? left : right,
            child: builder(context, first ? FoldSide.left : FoldSide.right),
          ),
        );
      },
    ),
    _ => builder(context, null),
  };
}

/// A side of a fold that runs down.
enum FoldSide { left, right }

/// One of two parts of a page beside each other. The Tab key and a screen reader go through all of it
/// before they go on to the other.
class PageHalf extends StatelessWidget {
  const PageHalf({required this.child, super.key});

  final Widget child;

  @override
  Widget build(BuildContext context) => Semantics(
    container: true,
    explicitChildNodes: true,
    child: FocusTraversalGroup(child: child),
  );
}
