import 'dart:io';

import 'package:anyaudiobook/initialization/data/initialize_dependencies.dart';
import 'package:anyaudiobook/initialization/models/dependencies.dart';
import 'package:flutter_test/flutter_test.dart';

import '../helpers/fake_preferences.dart';

void main() {
  test('a start that fails after the voices were opened closes them', () async {
    final directory = Directory.systemTemp.createTempSync('voices_step');
    addTearDown(() => directory.deleteSync(recursive: true));
    late Dependencies attempt;

    await expectLater(
      $initializeDependencies(
        steps: <String, InitializationStep>{
          'Preferences': (dependencies) =>
              (attempt = dependencies).sharedPreferences = FakePreferences(),
          'Voices': voicesStep(supportDirectory: () async => directory),
          'Database': (_) => throw const StorageFolderException('SomeError', 13),
        },
      ),
      throwsA(isA<InitializationException>().having((error) => error.step, 'step', 'Database')),
    );

    // The next try opens another one for the same files.
    expect(attempt.voiceDownloadBloc.isClosed, isTrue);
  });
}
