import 'dart:io';

import 'package:flutter/services.dart';

/// Loads the fonts the app is shown in, for tests of what stays in sight: the test font has other
/// widths. They stay loaded for the rest of the test file.
Future<void> loadAppFonts() async {
  for (final family in const ['Onest', 'Literata']) {
    final loader = FontLoader('packages/ui/$family')
      ..addFont(
        Future.value(ByteData.sublistView(File('packages/ui/fonts/$family.ttf').readAsBytesSync())),
      );
    await loader.load();
  }
}
