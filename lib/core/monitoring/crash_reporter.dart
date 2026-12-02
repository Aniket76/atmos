/// Sends errors to a crash-reporting service.
///
/// App code never calls Crashlytics directly, only this, so the backend can be
/// plugged in or swapped without touching callers. Until Firebase exists the
/// implementation is `LogOnlyCrashReporter`.
///
/// A reporter only reports. Callers log the error through `AppLogger`
/// themselves, so it stays in the dev log viewer whatever the backend.
abstract interface class CrashReporter {
  /// Reports [error]. [fatal] marks errors that nothing caught.
  Future<void> recordError(
    Object error,
    StackTrace? stackTrace, {
    bool fatal = false,
  });

  /// Adds a breadcrumb that is sent with the next report.
  Future<void> log(String message);

  /// Turns reporting on or off, for example from a privacy setting.
  Future<void> setCollectionEnabled({required bool enabled});
}
