import 'dart:ui' show DisplayFeature, DisplayFeatureState, DisplayFeatureType;

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ui/ui.dart' show BookCover;

import 'in_view.dart';

/// A half-open fold with [bounds], or a hinge there, which separates the screen also when flat.
DisplayFeature fold(Rect bounds, {bool hinge = false}) => DisplayFeature(
  bounds: bounds,
  type: hinge ? DisplayFeatureType.hinge : DisplayFeatureType.fold,
  state: hinge ? DisplayFeatureState.postureFlat : DisplayFeatureState.postureHalfOpened,
);

/// A half-open fold across the middle of a window of [size], or at [y].
DisplayFeature foldAcross(Size size, {double? y}) =>
    fold(Rect.fromLTWH(0, y ?? size.height / 2, size.width, 0));

/// The same, down it, or at [x].
DisplayFeature foldDown(Size size, {double? x}) =>
    fold(Rect.fromLTWH(x ?? size.width / 2, 0, 0, size.height));

/// Everything on show that is text, or a button, a card or a cover.
final Finder _things = find.byWidgetPredicate(
  (widget) =>
      widget is RichText ||
      widget is ButtonStyleButton ||
      widget is IconButton ||
      widget is InkWell ||
      widget is BookCover ||
      widget is Dialog,
);

/// What is seen of each of the texts, buttons and covers on screen, and what it is. [test] leaves
/// some out.
Iterable<(Rect, String)> visibleThings(
  WidgetTester tester, {
  bool Function(Element element)? test,
}) sync* {
  for (final element in _things.evaluate()) {
    if (test != null && !test(element)) continue;
    final box = element.renderObject;
    if (box is! RenderBox || !box.hasSize || box.size.isEmpty) continue;
    final rect = clipsOf(tester, box).fold(
      MatrixUtils.transformRect(box.getTransformTo(null), Offset.zero & box.size),
      (rect, clip) => rect.intersect(clip),
    );
    // A hair of a pixel is rounding.
    if (rect.width <= .5 || rect.height <= .5) continue;
    final widget = element.widget;
    yield (rect, widget is RichText ? '"${widget.text.toPlainText()}"' : '${widget.runtimeType}');
  }
}

/// Expects no text, button, card or cover to cross [fold].
void expectClearOfFold(WidgetTester tester, Rect fold, {String? reason}) {
  for (final (rect, what) in visibleThings(tester)) {
    expect(
      rect.deflate(.25).overlaps(fold),
      isFalse,
      reason: '$what at $rect crosses $fold ${reason ?? ''}',
    );
  }
}

/// Expects every text, button, card and cover to be clear of the [insets] at the sides and the top.
void expectClearOfInsets(WidgetTester tester, EdgeInsets insets, {String? reason}) {
  final window = Offset.zero & tester.view.physicalSize / tester.view.devicePixelRatio;
  final clear = insets.copyWith(bottom: 0).deflateRect(window).inflate(.5);
  for (final (rect, what) in visibleThings(tester)) {
    expect(clear.expandToInclude(rect), clear, reason: '$what at $rect ${reason ?? ''}');
  }
}
