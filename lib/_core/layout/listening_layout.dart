import 'dart:math' as math;
import 'dart:ui' show DisplayFeature, DisplayFeatureState, DisplayFeatureType;

import 'package:flutter/widgets.dart';

/// How the listening screen arranges the text and what goes with it.
enum ListeningPanes {
  /// The text only; chapters and notes open as sheets.
  textOnly,

  /// The text, and one pane that switches between notes and chapters.
  textAndPane,

  /// Chapters, the text with the controls, and notes, side by side.
  chaptersTextNotes,

  /// The text above a fold that runs across, large controls below it.
  foldAcross,
}

/// Where the playback controls stand.
enum ControlsPlace { bottom, rightEdge }

/// Where the app's tabs stand.
enum TabsPlace { bottom, rightEdge, leftRail }

/// The width of the tabs where they stand at a side, without the window's inset there.
const double sideTabsWidth = 88;

/// From this inset at a side on, the tabs stand within it: the folding iPhone keeps its clock and
/// camera at the top and bottom of that edge and leaves the middle free. Phones sideways have
/// about 60, with the camera in the middle.
const double _roomyInset = 80;

/// Whether tabs at a side whose inset is [inset] stand within that inset.
bool tabsShareInset(double inset) => inset >= _roomyInset;

/// The whole width of the tabs at a side of the window whose inset is [inset].
double sideStripWidth(double inset) =>
    tabsShareInset(inset) ? math.max(sideTabsWidth, inset) : sideTabsWidth + inset;

const double _columnsMinWidth = 1100;
const double _columnsMinHeight = 700;
const double _paneMinWidth = 800;
const double _paneMinHeight = 480;

/// A window lower than this, and at least [_stripMinWidth] wide, has no height to spare for
/// controls at the bottom.
const double _stripBelowHeight = 700;
const double _stripMinWidth = 440;
const double _railMinWidth = 600;

/// The layout of a window, chosen from its size and folds only: never from the device or the
/// orientation.
final class ListeningLayout {
  const ListeningLayout._({
    required this.panes,
    required this.controls,
    required this.tabs,
    required this.fold,
  });

  /// The layout of a [window] with the display [features] of `MediaQuery.displayFeatures`.
  factory ListeningLayout.of(Size window, {List<DisplayFeature> features = const []}) {
    final fold = _foldOf(features);
    final Size(:width, :height) = window;
    final panes = switch (fold) {
      final Rect bounds when bounds.width > bounds.height => ListeningPanes.foldAcross,
      Rect() => ListeningPanes.textAndPane,
      null when width >= _columnsMinWidth && height >= _columnsMinHeight =>
        ListeningPanes.chaptersTextNotes,
      null when width >= _paneMinWidth && width > height && height >= _paneMinHeight =>
        ListeningPanes.textAndPane,
      null => ListeningPanes.textOnly,
    };
    final controls =
        panes != ListeningPanes.foldAcross && height < _stripBelowHeight && width >= _stripMinWidth
        ? ControlsPlace.rightEdge
        : ControlsPlace.bottom;
    final tabs = switch (controls) {
      // A rail or a strip at a side would cross a fold that runs across, or one down close to that
      // side. The bar at the bottom divides at a fold that runs down.
      _ when panes == ListeningPanes.foldAcross => TabsPlace.bottom,
      ControlsPlace.rightEdge when fold != null && fold.right > width - sideTabsWidth =>
        TabsPlace.bottom,
      ControlsPlace.bottom when fold != null && fold.left < sideTabsWidth => TabsPlace.bottom,
      ControlsPlace.rightEdge => TabsPlace.rightEdge,
      ControlsPlace.bottom when width >= _railMinWidth => TabsPlace.leftRail,
      ControlsPlace.bottom => TabsPlace.bottom,
    };
    return ListeningLayout._(panes: panes, controls: controls, tabs: tabs, fold: fold);
  }

  final ListeningPanes panes;
  final ControlsPlace controls;
  final TabsPlace tabs;

  /// The half-open or separating fold, which no text or button may cross; null without one.
  final Rect? fold;

  /// A fold counts when it is half open, or when it is a hinge, which separates the screen even
  /// when flat. A flat, seamless fold is ignored.
  static Rect? _foldOf(List<DisplayFeature> features) {
    for (final DisplayFeature(:bounds, :type, :state) in features) {
      final counts = switch (type) {
        DisplayFeatureType.hinge => true,
        DisplayFeatureType.fold => state == DisplayFeatureState.postureHalfOpened,
        DisplayFeatureType.cutout || DisplayFeatureType.unknown => false,
      };
      if (counts) return bounds;
    }
    return null;
  }
}

/// The width of the left of two halves that meet at the fold, or in the middle of the window, for a
/// screen of the tabs.
double leftHalfWidthOf(BuildContext context) {
  // What stands left of the content, a rail or the screen's inset, is taken from the left half, so
  // that the halves meet in the middle. The view is asked: MediaQuery here has had both taken off.
  final view = View.of(context);
  final inset = view.padding.left / view.devicePixelRatio;
  final layout = context.listeningLayout;
  final start = layout.tabs == TabsPlace.leftRail ? sideStripWidth(inset) : inset;
  return (layout.fold?.left ?? MediaQuery.sizeOf(context).width / 2) - start;
}

/// `context.listeningLayout`: the layout of the window this context is in. Rebuilds on every change
/// of the window's size or folds, so read it in a screen's root, not in small widgets.
extension ListeningLayoutContext on BuildContext {
  ListeningLayout get listeningLayout =>
      ListeningLayout.of(MediaQuery.sizeOf(this), features: MediaQuery.displayFeaturesOf(this));
}
