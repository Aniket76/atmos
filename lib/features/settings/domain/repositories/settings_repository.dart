import 'package:weather_app/core/error/result.dart';
import 'package:weather_app/core/utils/units.dart';
import 'package:weather_app/features/location/domain/entities/city.dart';
import 'package:weather_app/features/settings/domain/entities/app_language.dart';
import 'package:weather_app/features/settings/domain/entities/app_settings.dart';
import 'package:weather_app/features/settings/domain/entities/app_theme_mode.dart';

/// Reads and saves the user's app-wide preferences.
abstract interface class SettingsRepository {
  /// The saved settings, with the default for any field that is missing or
  /// unreadable.
  Future<Result<AppSettings>> getSettings();

  /// Saves [city] as the home city, used when location is off.
  Future<Result<void>> setHomeCity(City city);

  /// The saved home city, or null when none is saved or it can't be read.
  Future<Result<City?>> getHomeCity();

  /// Saves [units] (D2: presentation converts; nothing is refetched).
  Future<Result<void>> setUnits(Units units);

  /// Saves [mode].
  Future<Result<void>> setThemeMode(AppThemeMode mode);

  /// Saves [language]. Once saved, the app stops following the device language.
  Future<Result<void>> setLanguage(AppLanguage language);
}
