import 'package:flutter/foundation.dart' show LicenseRegistry;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../helpers/fonts.dart';
import '../helpers/in_view.dart';
import '../helpers/pages.dart';
import '../helpers/sizes.dart';

void main() {
  setUpAll(loadAppFonts);
  setUp(useOneLicence);
  tearDown(LicenseRegistry.reset);

  for (final size in const [
    Size(320, 320),
    Size(360, 640),
    Size(640, 360),
    Size(412, 915),
    Size(466, 678),
    Size(951, 669),
    Size(1180, 820),
    Size(1440, 900),
  ]) {
    group('${size.width.round()}x${size.height.round()} fits', () {
      for (final MapEntry(key: page, value: open) in pages.entries) {
        testWidgets(page, (tester) async {
          for (final (locale, scale) in textSettings) {
            final reason = 'in $locale, text $scale';
            setLargeText(tester, size, locale, scale: scale);
            await open(PageRun(tester, locale));
            expect(tester.takeException(), isNull, reason: reason);
            // What is cut off on Flutter's own pages is not the app's.
            if (!isOurs(page)) continue;
            expectWholeWords(tester, except: bookTitles, reason: reason);
            // Every button can be brought into sight whole.
            for (final button in buttonsOnTop()) {
              if (button.evaluate().isEmpty) continue;
              await tester.ensureVisible(button);
              await tester.pump();
              expect(tester.takeException(), isNull, reason: reason);
              expectInView(tester, button, reason: reason);
            }
          }
        });
      }
    });
  }
}
