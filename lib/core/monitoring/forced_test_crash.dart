import 'dart:async';

/// The error Settings → Developer → Force crash throws (dev flavor), to check
/// crash reporting end to end.
///
/// An [Error], not an exception: nothing should catch it.
final class ForcedTestCrash extends Error {
  @override
  String toString() => 'ForcedTestCrash: Forced test crash from Settings (dev)';
}

/// Throws [ForcedTestCrash] on the next event-loop turn.
///
/// Outside the caller's stack nothing can catch it, so it reaches the global
/// handlers (`PlatformDispatcher.onError`) as uncaught: logged through
/// `AppLogger` and sent to `CrashReporter` as fatal.
void throwForcedTestCrash() => Timer.run(() => throw ForcedTestCrash());
