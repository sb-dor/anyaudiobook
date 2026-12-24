import 'package:anyaudiobook/settings/bloc/settings_bloc.dart';
import 'package:anyaudiobook/settings/data/settings_repository.dart';
import 'package:anyaudiobook/settings/models/app_settings.dart';
import 'package:bloc/bloc.dart';
import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:flutter_test/flutter_test.dart';

import '../helpers/fake_preferences.dart';

const AppSettings _changed = AppSettings(
  theme: ThemeChoice.dark,
  readingSize: 4,
  speed: .75,
  defaultVoice: 9,
  voiceChosen: true,
);

Future<AppSettings> _load(Map<String, Object> stored) =>
    SettingsRepositoryImpl(preferences: FakePreferences(stored)).load();

class _FailingRepository implements ISettingsRepository {
  @override
  Future<AppSettings> load() async => const AppSettings.defaults();

  @override
  Future<void> save(AppSettings settings) async => throw StateError('disk full');
}

void main() {
  group('SettingsRepository', () {
    test('nothing stored loads the defaults', () async {
      expect(
        await _load(const <String, Object>{}),
        const AppSettings(
          theme: ThemeChoice.system,
          readingSize: 1,
          speed: 1,
          defaultVoice: 0,
          voiceChosen: false,
        ),
      );
    });

    test('what was saved is loaded', () async {
      final preferences = FakePreferences();

      await SettingsRepositoryImpl(preferences: preferences).save(_changed);

      expect(await SettingsRepositoryImpl(preferences: preferences).load(), _changed);
    });

    test('a stored speed of 9 loads as 1', () async {
      expect((await _load(const {'settings.speed': 9.0})).speed, 1);
    });

    for (final speed in <double>[1, 1.25, 1.5, 2, .75]) {
      test('a stored speed of $speed is kept', () async {
        expect((await _load({'settings.speed': speed})).speed, speed);
      });
    }

    test('a whole speed stored as an int is kept', () async {
      expect((await _load(const {'settings.speed': 2})).speed, 2.0);
    });

    for (final (key, value) in <(String, Object)>[
      ('theme', 'sepia'),
      ('theme', 2),
      ('readingSize', 5),
      ('readingSize', -1),
      ('readingSize', '3'),
      ('speed', 'fast'),
      ('speed', double.nan),
      ('defaultVoice', 10),
      ('defaultVoice', -1),
      ('defaultVoice', 1.5),
      ('voiceChosen', 'true'),
      ('voiceChosen', <String>['true']),
    ]) {
      test('a stored $key of $value falls back to its default', () async {
        expect(await _load({'settings.$key': value}), const AppSettings.defaults());
      });
    }

    test('a broken value does not reset the others', () async {
      final settings = await _load(const {
        'settings.theme': 'dark',
        'settings.readingSize': 99,
        'settings.speed': 1.5,
        'settings.defaultVoice': 'three',
        'settings.voiceChosen': true,
      });

      expect(
        settings,
        const AppSettings(
          theme: ThemeChoice.dark,
          readingSize: 1,
          speed: 1.5,
          defaultVoice: 0,
          voiceChosen: true,
        ),
      );
    });
  });

  group('SettingsBloc', () {
    // As at startup: one event at a time (docs/rules/bloc.md).
    setUp(() {
      final transformer = Bloc.transformer;
      Bloc.transformer = sequential();
      addTearDown(() => Bloc.transformer = transformer);
    });

    test('a change emits successful with the new settings and stores them', () async {
      final preferences = FakePreferences();
      final bloc = SettingsBloc(repository: SettingsRepositoryImpl(preferences: preferences));
      addTearDown(bloc.close);
      const dark = AppSettings(
        theme: ThemeChoice.dark,
        readingSize: 1,
        speed: 1,
        defaultVoice: 0,
        voiceChosen: false,
      );

      final states = expectLater(
        bloc.stream,
        emitsInOrder(<Matcher>[
          isA<Settings$ProcessingState>().having(
            (s) => s.data,
            'data',
            const AppSettings.defaults(),
          ),
          isA<Settings$SuccessfulState>().having((s) => s.data, 'data', dark),
          isA<Settings$IdleState>().having((s) => s.data, 'data', dark),
        ]),
      );
      bloc.add(const SettingsEvent.themeChanged(ThemeChoice.dark));
      await states;

      expect(await SettingsRepositoryImpl(preferences: preferences).load(), dark);
    });

    test('changes added without waiting all survive', () async {
      final preferences = FakePreferences();
      final bloc = SettingsBloc(repository: SettingsRepositoryImpl(preferences: preferences));
      addTearDown(bloc.close);

      bloc
        ..add(const SettingsEvent.themeChanged(ThemeChoice.dark))
        ..add(const SettingsEvent.readingSizeChanged(4))
        ..add(const SettingsEvent.speedChanged(.75))
        ..add(const SettingsEvent.defaultVoiceChanged(9))
        ..add(const SettingsEvent.voiceChosen());
      await bloc.stream.where((s) => s is Settings$IdleState).take(5).last;

      expect(bloc.state.data, _changed);
      expect(await SettingsRepositoryImpl(preferences: preferences).load(), _changed);
    });

    test('a failed save keeps the old settings', () async {
      final bloc = SettingsBloc(repository: _FailingRepository());
      addTearDown(bloc.close);

      final states = expectLater(
        bloc.stream,
        emitsInOrder(<Matcher>[
          isA<Settings$ProcessingState>(),
          isA<Settings$ErrorState>()
              .having((s) => s.error, 'error', isStateError)
              .having((s) => s.data, 'data', const AppSettings.defaults()),
          isA<Settings$IdleState>(),
        ]),
      );
      bloc.add(const SettingsEvent.themeChanged(ThemeChoice.dark));
      await states;
    });
  });
}
