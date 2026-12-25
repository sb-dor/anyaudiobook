import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  for (final language in const ['en', 'ru']) {
    test('a size is not torn from its unit in $language', () {
      final file = File('lib/_core/localization/intl_$language.arb');
      final messages = jsonDecode(file.readAsStringSync()) as Map<String, Object?>;
      final sizes = [
        for (final message in messages.values.whereType<String>())
          if (message.contains(RegExp('MB|МБ'))) message,
      ];
      expect(sizes, isNotEmpty);
      for (final message in sizes) {
        expect(message, isNot(matches(RegExp('(?<!\u00a0)(MB|МБ)'))));
      }
    });
  }
}
