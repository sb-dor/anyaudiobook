import 'package:anyaudiobook/initialization/data/initialization.dart';
import 'package:anyaudiobook/initialization/models/dependencies.dart';
import 'package:anyaudiobook/settings/bloc/settings_bloc.dart';
import 'package:anyaudiobook/settings/data/settings_repository.dart';
import 'package:anyaudiobook/voice_download/bloc/voice_download_bloc.dart';
import 'package:database/database.dart';
import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

import '../helpers/fake_preferences.dart';
import '../helpers/fake_voice_download.dart';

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
    final voices = VoiceDownloadBloc(repository: FakeVoiceDownloadRepository());
    final spy = CloseSpy();
    final dependencies = Dependencies()
      ..settingsBloc = bloc
      ..voiceDownloadBloc = voices
      ..database = AppDatabase(NativeDatabase.memory().interceptWith(spy));

    await $disposeApp(dependencies);

    expect(bloc.isClosed, isTrue);
    expect(voices.isClosed, isTrue);
    expect(spy.closed, isTrue);
  });
}
