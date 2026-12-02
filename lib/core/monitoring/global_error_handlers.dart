import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:weather_app/core/monitoring/app_logger.dart';
import 'package:weather_app/core/monitoring/crash_reporter.dart';

/// Sends every uncaught error to [logger] and, as fatal, to [crashReporter].
///
/// Covers errors inside the framework (build, layout, paint, gestures) through
/// [FlutterError.onError], and every other uncaught error, sync or async,
/// through [PlatformDispatcher.onError]. Installed by `bootstrap.dart` before
/// the app starts.
void installGlobalErrorHandlers({
  required AppLogger logger,
  required CrashReporter crashReporter,
}) {
  FlutterError.onError = (details) {
    logger.error('Uncaught Flutter error', details.exception, details.stack);
    unawaited(
      crashReporter.recordError(details.exception, details.stack, fatal: true),
    );
  };
  PlatformDispatcher.instance.onError = (error, stackTrace) {
    logger.error('Uncaught error', error, stackTrace);
    unawaited(crashReporter.recordError(error, stackTrace, fatal: true));
    // Handled: the error is logged and reported, so the engine needn't print
    // it again.
    return true;
  };
}
