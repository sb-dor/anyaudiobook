import 'package:anyaudiobook/initialization/data/initialization.dart';
import 'package:anyaudiobook/initialization/models/dependencies.dart';
import 'package:anyaudiobook/settings/bloc/settings_bloc.dart';
import 'package:anyaudiobook/settings/data/settings_repository.dart';
import 'package:database/database.dart';
import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

import '../helpers/fake_preferences.dart';

/// Remembers that the database was closed.
class CloseSpy extends QueryInterceptor {
  bool closed = false;

  @override
  Future<void> close(QueryExecutor inner) {
    closed = true;
    return inner.close();
  }
}

void main() {
  test('disposing the app closes the settings bloc and the database', () async {
    final bloc = SettingsBloc(repository: SettingsRepositoryImpl(preferences: FakePreferences()));
    final spy = CloseSpy();
    final dependencies = Dependencies()
      ..settingsBloc = bloc
      ..database = AppDatabase(NativeDatabase.memory().interceptWith(spy));

    await $disposeApp(dependencies);

    expect(bloc.isClosed, isTrue);
    expect(spy.closed, isTrue);
  });
}
