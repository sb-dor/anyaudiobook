import 'package:anyaudiobook/_core/localization/generated/generated_localization.dart';
import 'package:anyaudiobook/settings/models/app_settings.dart';
import 'package:anyaudiobook/voices/data/sample_player.dart';
import 'package:anyaudiobook/voices/models/voice.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('the app has ten voices, each at the place of its number', (tester) async {
    expect(voices, hasLength(AppSettings.voiceCount));
    expect([for (final voice in voices) voice.index], [for (var i = 0; i < 10; i++) i]);
    expect(voices.where((voice) => voice.female), hasLength(5));
  });

  // As the samples say them.
  for (final (locale, names) in const [
    ('en', 'Nora Alice Vera June Mila Oscar Theo Daniel Max Leo'),
    ('ru', 'Нора Алиса Вера Джун Мила Оскар Тео Даниэль Макс Лео'),
  ]) {
    testWidgets('the voices have their names in $locale', (tester) async {
      final localization = lookupGeneratedLocalization(Locale(locale));
      expect([for (final voice in voices) voice.name(localization)].join(' '), names);
    });
  }

  testWidgets('every voice has its samples in the app', (tester) async {
    for (final voice in voices) {
      for (final russian in [false, true]) {
        final asset = sampleAsset(voice.index, russian: russian);
        final bytes = await tester.runAsync(() => rootBundle.load(asset));
        expect(bytes!.lengthInBytes, greaterThan(10000), reason: asset);
      }
    }
  });
}
