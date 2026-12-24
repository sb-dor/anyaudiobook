import 'package:flutter/rendering.dart' show RenderParagraph;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

/// Expects all of [finder] to be on screen: within the window and every scroll view around it.
void expectInView(WidgetTester tester, Finder finder) {
  final rect = tester.getRect(finder);
  final window = Offset.zero & tester.view.physicalSize / tester.view.devicePixelRatio;
  final clips = <Rect>[
    window,
    for (final element in find.ancestor(of: finder, matching: find.byType(Scrollable)).evaluate())
      tester.getRect(find.byWidget(element.widget)),
  ];
  for (final clip in clips) {
    // A hair of a pixel is rounding.
    expect(clip.inflate(.5).intersect(rect), rect, reason: '$rect is cut by $clip');
  }
}

final RegExp _word = RegExp(r'[\p{L}\p{N}]+', unicode: true);

/// Expects no word on screen to be broken in the middle for want of width.
void expectWholeWords(WidgetTester tester) {
  for (final paragraph in tester.renderObjectList<RenderParagraph>(find.byType(RichText))) {
    final text = paragraph.text.toPlainText();
    for (final word in _word.allMatches(text)) {
      final lines = {
        for (final box in paragraph.getBoxesForSelection(
          TextSelection(baseOffset: word.start, extentOffset: word.end),
        ))
          box.top.round(),
      };
      expect(lines.length, lessThan(2), reason: '"${word.group(0)}" is broken in "$text"');
    }
  }
}
