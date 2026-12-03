/// A source of the current time.
///
/// Staleness checks, hourly filtering and "Updated X ago" need a fixed "now"
/// in tests, and the stack has no clock package, so time goes through here.
abstract interface class Clock {
  /// The current time, in UTC.
  DateTime now();
}
