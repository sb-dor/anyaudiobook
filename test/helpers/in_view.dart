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
