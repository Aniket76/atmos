import 'package:injectable/injectable.dart';
import 'package:weather_app/core/error/result.dart';
import 'package:weather_app/core/error/result_guard.dart';
import 'package:weather_app/core/monitoring/app_logger.dart';
import 'package:weather_app/core/storage/preferences/preference_key.dart';
import 'package:weather_app/core/utils/units.dart';
import 'package:weather_app/features/location/domain/entities/city.dart';
import 'package:weather_app/features/settings/data/datasources/settings_local_data_source.dart';
import 'package:weather_app/features/settings/domain/entities/app_language.dart';
import 'package:weather_app/features/settings/domain/entities/app_settings.dart';
import 'package:weather_app/features/settings/domain/entities/app_theme_mode.dart';
import 'package:weather_app/features/settings/domain/repositories/settings_repository.dart';

/// [SettingsRepository] backed by SharedPreferences.
@LazySingleton(as: SettingsRepository)
class SettingsRepositoryImpl implements SettingsRepository {
  /// Creates a repository on [_local] that logs failed saves to [_logger].
  new(this._local, this._logger);

  final SettingsLocalDataSource _local;
  final AppLogger _logger;

  @override
  Future<Result<AppSettings>> getSettings() =>
      guardResult(() async => _local.read());

  @override
  Future<Result<void>> setHomeCity(City city) =>
      guardResult(() => _local.writeHomeCity(city));

  @override
  Future<Result<City?>> getHomeCity() =>
      guardResult(() async => _local.readHomeCity());

  @override
  Future<Result<void>> setUnits(Units units) =>
      _save(PreferenceKey.units, () => _local.writeUnits(units));

  @override
  Future<Result<void>> setThemeMode(AppThemeMode mode) =>
      _save(PreferenceKey.themeMode, () => _local.writeThemeMode(mode));

  @override
  Future<Result<void>> setLanguage(AppLanguage language) =>
      _save(PreferenceKey.locale, () => _local.writeLanguage(language));

  // The new value stays live for this session (PreferencesStore keeps it in
  // memory), so the cubit shows nothing; the log is the only trace.
  Future<Result<void>> _save(
    PreferenceKey key,
    Future<void> Function() write,
  ) async {
    final result = await guardResult(write);
    if (result case Err(:final failure)) {
      _logger.warning(
        'Could not save ${key.name} ($failure); kept for this session only',
      );
    }
    return result;
  }
}
