import 'dart:convert';

import 'package:injectable/injectable.dart';
import 'package:weather_app/core/monitoring/app_logger.dart';
import 'package:weather_app/core/storage/preferences/preference_key.dart';
import 'package:weather_app/core/storage/preferences/preferences_store.dart';
import 'package:weather_app/features/location/domain/entities/city.dart';
import 'package:weather_app/features/settings/data/mappers/home_city_mapper.dart';
import 'package:weather_app/features/settings/domain/entities/app_language.dart';
import 'package:weather_app/features/settings/domain/entities/app_settings.dart';
import 'package:weather_app/features/settings/domain/entities/app_theme_mode.dart';
import 'package:weather_app/features/settings/domain/entities/units.dart';

/// Reads and writes the saved settings in SharedPreferences.
@lazySingleton
class SettingsLocalDataSource {
  /// Creates a data source on [_store] that reports bad values to [_logger].
  new(this._store, this._logger);

  final PreferencesStore _store;
  final AppLogger _logger;

  /// The saved settings.
  ///
  /// Synchronous because the preferences are already in memory. Each field
  /// is parsed on its own, so one unreadable value (say, from a newer app
  /// version) falls back to its default without losing the others.
  AppSettings read() => AppSettings(
    units: _parse(PreferenceKey.units, Units.values) ?? Units.metric,
    themeMode:
        _parse(PreferenceKey.themeMode, AppThemeMode.values) ??
        AppThemeMode.system,
    language: _parse(PreferenceKey.locale, AppLanguage.values),
  );

  /// Saves [city] as the home city, as JSON under `homeCity`.
  ///
  /// Throws a `CacheException` when the disk write fails; the value still
  /// reads back for the rest of this session.
  Future<void> writeHomeCity(City city) => _store.setString(
    PreferenceKey.homeCity,
    jsonEncode(city.toHomeCityDto().toJson()),
  );

  T? _parse<T extends Enum>(PreferenceKey key, List<T> values) {
    final raw = _store.getString(key);
    if (raw == null) return null;
    final value = values.asNameMap()[raw];
    if (value == null) {
      _logger.warning('Ignoring saved ${key.name} "$raw"; using the default');
    }
    return value;
  }
}
