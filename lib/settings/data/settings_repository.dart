import 'package:anyaudiobook/settings/models/app_settings.dart';
import 'package:material_ui/material_ui.dart' show ThemeMode;
import 'package:shared_preferences/shared_preferences.dart';

/// Keeps the settings between launches.
abstract interface class ISettingsRepository {
  /// The stored settings, with the default in place of every value that is missing or unusable.
  Future<AppSettings> load();

  Future<void> save(AppSettings settings);
}

/// [ISettingsRepository] in the device's preferences.
final class SettingsRepositoryImpl implements ISettingsRepository {
  SettingsRepositoryImpl({required SharedPreferencesWithCache preferences})
    : _theme = _Entry(
        preferences: preferences,
        key: 'settings.theme',
        decode: (stored) => ThemeMode.values.asNameMap()[stored],
        write: (key, value) => preferences.setString(key, value.name),
      ),
      _readingSize = _Entry(
        preferences: preferences,
        key: 'settings.readingSize',
        decode: (stored) => switch (stored) {
          final int index when index >= 0 && index < AppSettings.readingSizes.length => index,
          _ => null,
        },
        write: preferences.setInt,
      ),
      _speed = _Entry(
        preferences: preferences,
        key: 'settings.speed',
        // Some platforms give a whole double back as an int.
        decode: (stored) => switch (stored) {
          final num speed when AppSettings.speeds.contains(speed) => speed.toDouble(),
          _ => null,
        },
        write: preferences.setDouble,
      ),
      _defaultVoice = _Entry(
        preferences: preferences,
        key: 'settings.defaultVoice',
        decode: (stored) => switch (stored) {
          final int voice when voice >= 0 && voice < AppSettings.voiceCount => voice,
          _ => null,
        },
        write: preferences.setInt,
      ),
      _voiceChosen = _Entry(
        preferences: preferences,
        key: 'settings.voiceChosen',
        decode: (stored) => stored is bool ? stored : null,
        write: preferences.setBool,
      );

  final _Entry<ThemeMode> _theme;
  final _Entry<int> _readingSize;
  final _Entry<double> _speed;
  final _Entry<int> _defaultVoice;
  final _Entry<bool> _voiceChosen;

  @override
  Future<AppSettings> load() async {
    const defaults = AppSettings.defaults();
    return AppSettings(
      theme: _theme.read() ?? defaults.theme,
      readingSize: _readingSize.read() ?? defaults.readingSize,
      speed: _speed.read() ?? defaults.speed,
      defaultVoice: _defaultVoice.read() ?? defaults.defaultVoice,
      voiceChosen: _voiceChosen.read() ?? defaults.voiceChosen,
    );
  }

  @override
  Future<void> save(AppSettings settings) async {
    await _theme.write(settings.theme);
    await _readingSize.write(settings.readingSize);
    await _speed.write(settings.speed);
    await _defaultVoice.write(settings.defaultVoice);
    await _voiceChosen.write(settings.voiceChosen);
  }
}

/// One value in the preferences, declared once: its key and how it is written and read.
final class _Entry<T extends Object> {
  const _Entry({
    required this._preferences,
    required this._key,
    required this._decode,
    required this._write,
  });

  final SharedPreferencesWithCache _preferences;
  final String _key;
  final T? Function(Object stored) _decode;
  final Future<void> Function(String key, T value) _write;

  /// `null` when nothing is stored, or something [_decode] cannot use, of whatever type.
  T? read() => switch (_preferences.get(_key)) {
    final Object stored => _decode(stored),
    null => null,
  };

  Future<void> write(T value) => _write(_key, value);
}
