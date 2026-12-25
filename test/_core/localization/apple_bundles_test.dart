import 'dart:io';

import 'package:anyaudiobook/_core/localization/localization.dart';
import 'package:flutter_test/flutter_test.dart';

/// iOS and macOS draw their own parts of the app, such as the file picker, only in a language the
/// bundle names, and offer only those as the language of the app in the settings of the system.
void main() {
  for (final platform in const ['ios', 'macos']) {
    test('the bundle for $platform names every language of the app', () {
      final plist = File('$platform/Runner/Info.plist').readAsStringSync();
      final named = RegExp(
        r'<key>CFBundleLocalizations</key>\s*<array>(.*?)</array>',
        dotAll: true,
      ).firstMatch(plist)?.group(1);
      expect(named, isNotNull);
      expect(
        [for (final match in RegExp('<string>(.*?)</string>').allMatches(named!)) match.group(1)],
        unorderedEquals([for (final locale in Localization.supportedLocales) locale.languageCode]),
      );
    });
  }
}
