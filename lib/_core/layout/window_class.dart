import 'package:flutter/widgets.dart';

/// Material 3 window size classes, by the width of the window in logical pixels.
enum WindowClass implements Comparable<WindowClass> {
  /// Under 600: phones in portrait, narrow split screens.
  compact(0),

  /// 600 to 839: tablets in portrait, foldables.
  medium(600),

  /// 840 to 1199: tablets in landscape, small desktop windows.
  expanded(840),

  /// 1200 to 1599: desktop windows.
  large(1200),

  /// 1600 and wider.
  extraLarge(1600);

  const WindowClass(this.minWidth);

  /// The narrowest width of this class.
  final double minWidth;

  /// The class of a window [width] wide.
  static WindowClass of(double width) =>
      values.lastWhere((windowClass) => width >= windowClass.minWidth, orElse: () => compact);

  bool operator >=(WindowClass other) => index >= other.index;

  bool operator <(WindowClass other) => index < other.index;

  @override
  int compareTo(WindowClass other) => index - other.index;
}

/// `context.windowClass` in the root widget of a screen.
extension WindowClassContext on BuildContext {
  /// The class of the window (the `View`) this context is in. Rebuilds on every size change of
  /// the window, so read it in the screen's root, not in small widgets: they use `LayoutBuilder`.
  WindowClass get windowClass => WindowClass.of(MediaQuery.sizeOf(this).width);
}
