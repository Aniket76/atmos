import 'package:injectable/injectable.dart';
import 'package:weather_app/core/monitoring/app_logger.dart';
import 'package:weather_app/core/monitoring/crash_reporter.dart';

/// A [CrashReporter] that sends nothing and notes each report in the log.
///
/// Registered for both flavors until the Firebase projects exist; Crashlytics
/// then becomes a second implementation. The caller has already logged the
/// error itself, so this only adds a debug trace of what would be sent.
@LazySingleton(as: CrashReporter)
class LogOnlyCrashReporter implements CrashReporter {
  /// Creates a reporter that writes its traces to [_logger].
  new(this._logger);

  final AppLogger _logger;
  bool _enabled = true;

  @override
  Future<void> recordError(
    Object error,
    StackTrace? stackTrace, {
    bool fatal = false,
  }) async {
    if (!_enabled) return;
    _logger.debug(
      'Crash report not sent (${fatal ? 'fatal' : 'non-fatal'}): $error',
    );
  }

  @override
  Future<void> log(String message) async {
    if (!_enabled) return;
    _logger.debug('Crash breadcrumb: $message');
  }

  @override
  Future<void> setCollectionEnabled({required bool enabled}) async {
    _enabled = enabled;
  }
}
