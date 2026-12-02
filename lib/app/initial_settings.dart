import 'package:weather_app/core/error/failures.dart';
import 'package:weather_app/core/error/result.dart';
import 'package:weather_app/core/monitoring/app_logger.dart';
import 'package:weather_app/features/settings/domain/entities/app_settings.dart';
import 'package:weather_app/features/settings/domain/usecases/get_settings_use_case.dart';

/// The settings for the first frame.
///
/// A read failure must not stop the app starting, so it falls back to
/// [AppSettings.defaults] and logs a warning.
Future<AppSettings> loadInitialSettings({
  required GetSettings getSettings,
  required AppLogger logger,
}) async => switch (await getSettings()) {
  Success(:final value) => value,
  Err(:final failure) => _fallback(failure, logger),
};

AppSettings _fallback(Failure failure, AppLogger logger) {
  logger.warning('Could not load saved settings ($failure); using defaults');
  return AppSettings.defaults;
}
