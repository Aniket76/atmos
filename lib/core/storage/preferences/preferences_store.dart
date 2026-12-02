import 'package:injectable/injectable.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:weather_app/core/error/exceptions.dart';
import 'package:weather_app/core/storage/preferences/preference_key.dart';

/// Typed access to SharedPreferences, for feature data sources only.
///
/// Every value is loaded into memory at startup (`bootstrap.dart` waits for
/// it), so reads are synchronous: saved settings are ready before the first
/// frame (F1). Writes update memory at once and then disk. A failed write
/// throws a [CacheException]; the new value stays readable for this session
/// but isn't saved.
@lazySingleton
class PreferencesStore {
  /// Creates a store on [_preferences], whose cache allowlist must hold every
  /// [PreferenceKey].
  new(this._preferences);

  final SharedPreferencesWithCache _preferences;

  /// The string saved under [key], or null if there is none.
  String? getString(PreferenceKey key) => _preferences.getString(key.name);

  /// The bool saved under [key], or null if there is none.
  bool? getBool(PreferenceKey key) => _preferences.getBool(key.name);

  /// Saves [value] under [key].
  Future<void> setString(PreferenceKey key, String value) =>
      _write(key, () => _preferences.setString(key.name, value));

  /// Saves [value] under [key].
  Future<void> setBool(PreferenceKey key, {required bool value}) =>
      _write(key, () => _preferences.setBool(key.name, value));

  /// Deletes the value saved under [key], if any.
  Future<void> remove(PreferenceKey key) =>
      _write(key, () => _preferences.remove(key.name));

  Future<void> _write(PreferenceKey key, Future<void> Function() write) async {
    try {
      await write();
    } on Exception catch (e, stackTrace) {
      Error.throwWithStackTrace(
        CacheException('Could not save preference "${key.name}": $e'),
        stackTrace,
      );
    }
  }
}
