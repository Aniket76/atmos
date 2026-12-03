import 'package:flutter/widgets.dart';

/// Atmos motion tokens (DESIGN.md §3.9): durations and their paired curves.
abstract final class AppDurations {
  /// 120 ms: press states, star toggle. Pair with [fastCurve].
  static const Duration fast = Duration(milliseconds: 120);

  /// 220 ms: theme and units cross-fade, sheet open. Pair with [baseCurve].
  static const Duration base = Duration(milliseconds: 220);

  /// 360 ms: hero tint change, page transitions. Pair with [slowCurve].
  static const Duration slow = Duration(milliseconds: 360);

  /// 4 s: how long a snackbar without an action stays (DESIGN.md §5.1).
  static const Duration snackBar = Duration(seconds: 4);

  /// 6 s: how long a snackbar with an action stays, so there's time to reach
  /// the action (DESIGN.md §5.1).
  static const Duration snackBarWithAction = Duration(seconds: 6);

  /// Curve for [fast].
  static const Curve fastCurve = Curves.easeOut;

  /// Curve for [base].
  static const Curve baseCurve = Curves.easeOutCubic;

  /// Curve for [slow].
  static const Curve slowCurve = Curves.easeInOutCubic;

  /// Returns [duration], or [Duration.zero] when the user has asked the
  /// platform to reduce motion (`MediaQuery.disableAnimations`).
  ///
  /// Use this for every explicit animation so reduce-motion is respected in
  /// one place rather than checked ad hoc in widgets.
  static Duration resolve(BuildContext context, Duration duration) =>
      resolveFor(
        duration,
        disableAnimations: MediaQuery.disableAnimationsOf(context),
      );

  /// Returns [duration], or [Duration.zero] when [disableAnimations].
  ///
  /// For code above `MaterialApp`'s `MediaQuery`, such as `App`'s theme fade.
  static Duration resolveFor(
    Duration duration, {
    required bool disableAnimations,
  }) => disableAnimations ? Duration.zero : duration;
}
