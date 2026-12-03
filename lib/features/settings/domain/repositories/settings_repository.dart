import 'package:weather_app/core/error/result.dart';
import 'package:weather_app/features/location/domain/entities/city.dart';
import 'package:weather_app/features/settings/domain/entities/app_settings.dart';

/// Reads and saves the user's app-wide preferences.
///
/// Phase 4 adds the rest of the update methods.
abstract interface class SettingsRepository {
  /// The saved settings, with the default for any field that is missing or
  /// unreadable.
  Future<Result<AppSettings>> getSettings();

  /// Saves [city] as the home city, used when location is off.
  Future<Result<void>> setHomeCity(City city);

  /// The saved home city, or null when none is saved or it can't be read.
  Future<Result<City?>> getHomeCity();
}
