import 'package:anyaudiobook/voices/data/voice_licence.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ui/ui.dart' show registerFontLicenses;

void main() {
  testWidgets('the licence page lists the licence of the voices beside those of the fonts', (
    tester,
  ) async {
    LicenseRegistry.reset();
    addTearDown(LicenseRegistry.reset);
    registerFontLicenses();
    registerVoiceLicence();

    final entries = await tester.runAsync(() => LicenseRegistry.licenses.toList());

    final texts = {
      for (final entry in entries!)
        entry.packages.single: entry.paragraphs.map((paragraph) => paragraph.text).join('\n'),
    };
    expect(texts.keys, containsAll(<String>['Onest', 'Literata', 'Supertonic 3']));
    expect(
      texts['Supertonic 3'],
      allOf(
        contains('BigScience Open RAIL-M License'),
        // The restrictions on use have to be passed on with it.
        contains('Use Restrictions'),
      ),
    );
  });
}
