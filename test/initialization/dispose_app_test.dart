import 'package:anyaudiobook/initialization/data/initialization.dart';
import 'package:anyaudiobook/initialization/models/dependencies.dart';
import 'package:anyaudiobook/settings/bloc/settings_bloc.dart';
import 'package:anyaudiobook/settings/data/settings_repository.dart';
import 'package:flutter_test/flutter_test.dart';

import '../helpers/fake_preferences.dart';

void main() {
  test('disposing the app closes the settings bloc', () async {
    final bloc = SettingsBloc(repository: SettingsRepositoryImpl(preferences: FakePreferences()));
    final dependencies = Dependencies()..settingsBloc = bloc;

    await $disposeApp(dependencies);

    expect(bloc.isClosed, isTrue);
  });
}
