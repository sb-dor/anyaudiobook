import 'package:anyaudiobook/_core/layout/listening_layout.dart';
import 'package:flutter/widgets.dart';

/// A half holds a page, or a part of one, when it is this wide, and by [_minTextWidth] more for text
/// of the usual size. That is what the longest Russian words of buttons and rows need.
const double _minWidth = 150;
const double _minTextWidth = 120;

/// A part above a fold that is lower has no room for a page or a question with its buttons.
const double _minHeight = 240;

/// Whether a half of [width] has room for a page.
///
/// `scale(1)` tells how much small text grows. A width is no size of text: Android lets large sizes
/// grow less, and would leave the width as it is.
bool fitsHalf(double width, TextScaler textScaler) =>
    width >= _minWidth + _minTextWidth * textScaler.scale(1);

/// Whether what stands on one side of a fold that runs down takes the left one: it does, unless
/// only the right one, or neither but the right one more, has the room.
bool standsLeft({required double left, required double right, required TextScaler textScaler}) =>
    left >= right || fitsHalf(left, textScaler);

/// The same for a fold that runs across: whether a page [height] high from the top of the window
/// takes the part above the [fold].
bool standsAbove(Rect fold, double height) =>
    fold.top >= _minHeight || fold.top >= height - fold.bottom;

/// The part of a [window] beside or above its [fold] in which a whole page, a sheet or a dialog
/// stands.
Rect _sideOf(Size window, Rect fold, TextScaler textScaler) {
  final Size(:width, :height) = window;
  if (fold.width > fold.height) {
    return standsAbove(fold, height)
        ? Rect.fromLTRB(0, 0, width, fold.top)
        : Rect.fromLTRB(0, fold.bottom, width, height);
  }
  return standsLeft(left: fold.left, right: width - fold.right, textScaler: textScaler)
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
Offset? foldAnchorOf(BuildContext context) => _windowSideOf(context)?.center;

Rect? _windowSideOf(BuildContext context) {
  final window = MediaQueryData.fromView(View.of(context));
  final fold = ListeningLayout.of(window.size, features: window.displayFeatures).fold;
  return fold == null ? null : _sideOf(window.size, fold, MediaQuery.textScalerOf(context));
}

/// The space around a dialog: less than Flutter's where the window, or the side of a fold, is too
/// narrow for the words of the dialog.
EdgeInsets dialogInsetsOf(BuildContext context) {
  final width = _windowSideOf(context)?.width ?? MediaQuery.sizeOf(context).width;
  return EdgeInsets.symmetric(
    horizontal: fitsHalf(width, MediaQuery.textScalerOf(context)) ? 40 : 16,
    vertical: 24,
  );
}
