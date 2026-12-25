import 'package:flutter/rendering.dart' show RenderAbstractViewport, RenderParagraph;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

/// The window, and every scroll view [object] is drawn in. A menu is drawn above them, though its
/// widget stands in one.
Iterable<Rect> clipsOf(WidgetTester tester, RenderObject object) sync* {
  yield Offset.zero & tester.view.physicalSize / tester.view.devicePixelRatio;
  for (var parent = object.parent; parent != null; parent = parent.parent) {
    if (parent is RenderAbstractViewport && parent is RenderBox) {
      final view = parent as RenderBox;
      yield MatrixUtils.transformRect(view.getTransformTo(null), Offset.zero & view.size);
    }
  }
}

/// Where [element] is in the window.
Rect rectOf(Element element) {
  final box = element.renderObject! as RenderBox;
  return MatrixUtils.transformRect(box.getTransformTo(null), Offset.zero & box.size);
}

/// Expects all of [finder] to be on screen: within the window and every scroll view around it.
void expectInView(WidgetTester tester, Finder finder, {String reason = ''}) =>
    expectShown(tester, tester.element(finder), reason: reason);

/// The same for an element at hand.
void expectShown(WidgetTester tester, Element element, {String reason = ''}) {
  final rect = rectOf(element);
  for (final clip in clipsOf(tester, element.renderObject!)) {
    // A hair of a pixel is rounding.
    expect(clip.inflate(.5).intersect(rect), rect, reason: '$rect is cut by $clip $reason');
  }
}

final RegExp _word = RegExp(r'[\p{L}\p{N}]+', unicode: true);

/// Expects no word on screen to be broken in the middle for want of width. A text with one of [except],
/// or within [exceptIn], may have some: the title of a book can have any word.
void expectWholeWords(
  WidgetTester tester, {
  Set<String> except = const {},
  Finder? exceptIn,
  String reason = '',
}) {
  final excepted = exceptIn == null
      ? const <RenderObject>{}
      : tester
            .renderObjectList(find.descendant(of: exceptIn, matching: find.byType(RichText)))
            .toSet();
  for (final paragraph in tester.renderObjectList<RenderParagraph>(find.byType(RichText))) {
    if (excepted.contains(paragraph)) continue;
    final text = paragraph.text.toPlainText();
    if (except.any(text.contains)) continue;
    for (final word in _word.allMatches(text)) {
      final lines = {
        for (final box in paragraph.getBoxesForSelection(
          TextSelection(baseOffset: word.start, extentOffset: word.end),
        ))
          box.top.round(),
      };
      expect(lines.length, lessThan(2), reason: '"${word.group(0)}" is broken in "$text" $reason');
    }
  }
}
