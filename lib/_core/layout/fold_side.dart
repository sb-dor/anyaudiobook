import 'package:anyaudiobook/_core/layout/listening_layout.dart';
import 'package:flutter/widgets.dart';

/// A side of a fold holds a page when it is this wide, and by [_minTextWidth] more for text of the
/// usual size. That is what the longest Russian words of buttons and rows need.
const double _minWidth = 150;
const double _minTextWidth = 120;

/// A lower part above a fold has no room for a page or a question with its buttons.
const double _minHeight = 240;

/// Whether a page fits into [width], beside a fold that runs down.
///
/// `scale(1)` tells how much small text grows. A width is no size of text: Android lets large sizes
/// grow less, and would leave the width as it is.
bool fitsBesideFold(double width, TextScaler textScaler) =>
    width >= _minWidth + _minTextWidth * textScaler.scale(1);

/// Whether what stands on one side of a fold that runs down takes the left one: it does, unless
/// only the right one, or neither but the right one more, has the room.
bool standsLeft({required double left, required double right, required TextScaler textScaler}) =>
    left >= right || fitsBesideFold(left, textScaler);

/// The part of a [window] beside or above its [fold] in which a whole page, a sheet or a dialog
/// stands.
Rect _sideOf(Size window, Rect fold, TextScaler textScaler) {
  final Size(:width, :height) = window;
  if (fold.width > fold.height) {
    final below = height - fold.bottom;
    return fold.top >= _minHeight || fold.top >= below
        ? Rect.fromLTRB(0, 0, width, fold.top)
        : Rect.fromLTRB(0, fold.bottom, width, height);
  }
  final right = width - fold.right;
  return standsLeft(left: fold.left, right: right, textScaler: textScaler)
      ? Rect.fromLTRB(0, 0, fold.left, height)
      : Rect.fromLTRB(fold.right, 0, width, height);
}

/// The side a page stands on in the window of [context]; null without a fold that counts.
Rect? pageSideOf(BuildContext context) => switch (context.listeningLayout.fold) {
  final Rect fold => _sideOf(MediaQuery.sizeOf(context), fold, MediaQuery.textScalerOf(context)),
  null => null,
};

/// A point on the side where a sheet or a dialog opens, for their `anchorPoint`: the side of the
/// pages. The window itself is asked, since a page on one side of a fold is not told of it. Read it
/// when they open, not in a build.
Offset? foldAnchorOf(BuildContext context) {
  final window = MediaQueryData.fromView(View.of(context));
  final fold = ListeningLayout.of(window.size, features: window.displayFeatures).fold;
  return fold == null ? null : _sideOf(window.size, fold, MediaQuery.textScalerOf(context)).center;
}
