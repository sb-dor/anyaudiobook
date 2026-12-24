import 'dart:io';

import 'package:anyaudiobook/initialization/data/initialization.dart';
import 'package:anyaudiobook/initialization/models/dependencies.dart';
import 'package:anyaudiobook/settings/bloc/settings_bloc.dart';
import 'package:anyaudiobook/settings/data/settings_repository.dart';
import 'package:anyaudiobook/voice_download/bloc/voice_download_bloc.dart';
import 'package:database/database.dart';
import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

import '../helpers/captured_stderr.dart';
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
  test('disposing the app closes the listening, the settings bloc and the database', () async {
    final bloc = SettingsBloc(repository: SettingsRepositoryImpl(preferences: FakePreferences()));
    final voices = VoiceDownloadBloc(repository: FakeVoiceDownloadRepository());
    final spy = CloseSpy();
    // The last place is still to be stored when the listening closes.
    final closed = <(String, bool)>[];
    final dependencies = Dependencies()
      ..settingsBloc = bloc
      ..voiceDownloadBloc = voices
      ..database = AppDatabase(NativeDatabase.memory().interceptWith(spy));
    dependencies.listeningClosers.addAll(<Future<void> Function()>[
      () async => closed.add(('bloc', spy.closed)),
      () async => throw StateError('one that fails'),
      () async => closed.add(('output', spy.closed)),
    ]);

    // It only collects text: there is nothing to close.
    // ignore: close_sinks
    final console = CapturedStderr();
    await IOOverrides.runZoned(() => $disposeApp(dependencies), stderr: () => console);

    expect(console.text.toString(), contains('Closing the listening failed'));

    expect(closed, [('bloc', false), ('output', false)]);
    expect(bloc.isClosed, isTrue);
    expect(voices.isClosed, isTrue);
    expect(spy.closed, isTrue);
  });
}
