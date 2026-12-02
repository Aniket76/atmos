import 'package:flutter/foundation.dart';
import 'package:flutter/painting.dart';

/// The condition groups that have their own hero tint (DESIGN.md §3.2).
///
/// Only `clear` has a night variant in v1.
enum ConditionTintKey {
  /// Clear sky, sun above the horizon (800, day).
  clearDay,

  /// Clear sky after sunset (800, night).
  clearNight,

  /// Clouds (801–804).
  clouds,

  /// Rain (5xx).
  rain,

  /// Drizzle (3xx).
  drizzle,

  /// Thunderstorm (2xx).
  thunder,

  /// Snow (6xx).
  snow,

  /// Mist, haze, smoke, fog, dust (7xx).
  atmosphere,
}

/// A condition tint: the hero [container] colour and the [onContainer] colour
/// for all text and inline icons on it.
@immutable
class ConditionTint {
  /// Creates a tint pair.
  const new({required this.container, required this.onContainer});

  /// Linearly interpolates both colours of [a] and [b].
  factory lerp(ConditionTint a, ConditionTint b, double t) {
    return ConditionTint(
      container: Color.lerp(a.container, b.container, t)!,
      onContainer: Color.lerp(a.onContainer, b.onContainer, t)!,
    );
  }

  /// Hero, Day summary and icon-well background.
  final Color container;

  /// All text and inline icons on [container]. Never use `ink` on a tint.
  final Color onContainer;

  /// Muted hero text: [onContainer] at 72 % opacity, still ≥ 4.5:1 on
  /// [container].
  Color get onContainerMuted => onContainer.withValues(alpha: 0.72);

  @override
  bool operator ==(Object other) {
    return other is ConditionTint &&
        other.container == container &&
        other.onContainer == onContainer;
  }

  @override
  int get hashCode => Object.hash(container, onContainer);
}
