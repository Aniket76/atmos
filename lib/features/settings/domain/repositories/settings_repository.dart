import 'package:weather_app/core/error/result.dart';
import 'package:weather_app/features/settings/domain/entities/app_settings.dart';

/// Reads the user's saved app-wide preferences.
///
/// Phase 4 adds the update methods.
abstract interface class SettingsRepository {
  /// The saved settings, with the default for any field that is missing or
  /// unreadable.
  Future<Result<AppSettings>> getSettings();
}
