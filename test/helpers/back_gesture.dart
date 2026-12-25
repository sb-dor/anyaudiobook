import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import 'sizes.dart';

/// A slow swipe from the left edge of an Android window, as the engine tells of it, until the finger
/// is lifted; [commit] tells whether it was far enough.
Future<void> swipeBack(WidgetTester tester, {bool commit = true}) async {
  await _tell(tester, 'startBackGesture', 0);
  for (final progress in const [.1, .3, .5]) {
    await _tell(tester, 'updateBackGestureProgress', progress);
    await tester.pump(const Duration(milliseconds: 50));
  }
  await _tell(tester, commit ? 'commitBackGesture' : 'cancelBackGesture');
  await settle(tester);
}

Future<void> _tell(WidgetTester tester, String method, [double? progress]) =>
    tester.binding.defaultBinaryMessenger.handlePlatformMessage(
      SystemChannels.backGesture.name,
      SystemChannels.backGesture.codec.encodeMethodCall(
        MethodCall(
          method,
          progress == null
              ? null
              : <String, Object?>{
                  'touchOffset': <double>[5 + progress * 200, 400],
                  'progress': progress,
                  'swipeEdge': SwipeEdge.left.index,
                },
        ),
      ),
      (_) {},
    );
