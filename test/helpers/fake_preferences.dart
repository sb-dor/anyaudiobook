import 'package:shared_preferences/shared_preferences.dart';

/// The preferences in memory: the app reads and writes them without platform storage.
class FakePreferences implements SharedPreferencesWithCache {
  FakePreferences([Map<String, Object> values = const <String, Object>{}])
    : values = <String, Object>{...values};

  final Map<String, Object> values;

  @override
  Object? get(String key) => values[key];

  @override
  Future<void> setBool(String key, bool value) async => values[key] = value;

  @override
  Future<void> setInt(String key, int value) async => values[key] = value;

  @override
  Future<void> setDouble(String key, double value) async => values[key] = value;

  @override
  Future<void> setString(String key, String value) async => values[key] = value;

  @override
  Future<void> remove(String key) async => values.remove(key);

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}
