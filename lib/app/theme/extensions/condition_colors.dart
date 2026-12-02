import 'package:flutter/material.dart';
import 'package:weather_app/app/theme/extensions/condition_tint.dart';
import 'package:weather_app/app/theme/tokens/app_palette.dart';

/// The eight condition hero tints (DESIGN.md §3.2). Read via
/// `context.conditions`.
///
/// Use only on the hero card, the Day summary header, favourite icon wells
/// and the onboarding illustration. Never tint whole screens, app bars or nav
/// bars.
@immutable
class ConditionColors extends ThemeExtension<ConditionColors> {
  /// Creates a full set of tints. Use [light] or [dark] instead of building
  /// one by hand.
  const new({
    required this.clearDay,
    required this.clearNight,
    required this.clouds,
    required this.rain,
    required this.drizzle,
    required this.thunder,
    required this.snow,
    required this.atmosphere,
  });

  /// Light theme tints.
  static const light = ConditionColors(
    clearDay: ConditionTint(
      container: AppPalette.clearDayLight,
      onContainer: AppPalette.onClearDayLight,
    ),
    clearNight: ConditionTint(
      container: AppPalette.clearNightLight,
      onContainer: AppPalette.onClearNightLight,
    ),
    clouds: ConditionTint(
      container: AppPalette.cloudsLight,
      onContainer: AppPalette.onCloudsLight,
    ),
    rain: ConditionTint(
      container: AppPalette.rainTintLight,
      onContainer: AppPalette.onRainTintLight,
    ),
    drizzle: ConditionTint(
      container: AppPalette.drizzleLight,
      onContainer: AppPalette.onDrizzleLight,
    ),
    thunder: ConditionTint(
      container: AppPalette.thunderLight,
      onContainer: AppPalette.onThunderLight,
    ),
    snow: ConditionTint(
      container: AppPalette.snowLight,
      onContainer: AppPalette.onSnowLight,
    ),
    atmosphere: ConditionTint(
      container: AppPalette.atmosphereLight,
      onContainer: AppPalette.onAtmosphereLight,
    ),
  );

  /// Dark theme tints.
  static const dark = ConditionColors(
    clearDay: ConditionTint(
      container: AppPalette.clearDayDark,
      onContainer: AppPalette.onClearDayDark,
    ),
    clearNight: ConditionTint(
      container: AppPalette.clearNightDark,
      onContainer: AppPalette.onClearNightDark,
    ),
    clouds: ConditionTint(
      container: AppPalette.cloudsDark,
      onContainer: AppPalette.onCloudsDark,
    ),
    rain: ConditionTint(
      container: AppPalette.rainTintDark,
      onContainer: AppPalette.onRainTintDark,
    ),
    drizzle: ConditionTint(
      container: AppPalette.drizzleDark,
      onContainer: AppPalette.onDrizzleDark,
    ),
    thunder: ConditionTint(
      container: AppPalette.thunderDark,
      onContainer: AppPalette.onThunderDark,
    ),
    snow: ConditionTint(
      container: AppPalette.snowDark,
      onContainer: AppPalette.onSnowDark,
    ),
    atmosphere: ConditionTint(
      container: AppPalette.atmosphereDark,
      onContainer: AppPalette.onAtmosphereDark,
    ),
  );

  /// Clear sky, daytime.
  final ConditionTint clearDay;

  /// Clear sky, night.
  final ConditionTint clearNight;

  /// Clouds.
  final ConditionTint clouds;

  /// Rain.
  final ConditionTint rain;

  /// Drizzle.
  final ConditionTint drizzle;

  /// Thunderstorm.
  final ConditionTint thunder;

  /// Snow.
  final ConditionTint snow;

  /// Mist, haze, smoke, fog, dust.
  final ConditionTint atmosphere;

  /// The tint for [key].
  ConditionTint of(ConditionTintKey key) {
    return switch (key) {
      ConditionTintKey.clearDay => clearDay,
      ConditionTintKey.clearNight => clearNight,
      ConditionTintKey.clouds => clouds,
      ConditionTintKey.rain => rain,
      ConditionTintKey.drizzle => drizzle,
      ConditionTintKey.thunder => thunder,
      ConditionTintKey.snow => snow,
      ConditionTintKey.atmosphere => atmosphere,
    };
  }

  @override
  ConditionColors copyWith({
    ConditionTint? clearDay,
    ConditionTint? clearNight,
    ConditionTint? clouds,
    ConditionTint? rain,
    ConditionTint? drizzle,
    ConditionTint? thunder,
    ConditionTint? snow,
    ConditionTint? atmosphere,
  }) {
    return ConditionColors(
      clearDay: clearDay ?? this.clearDay,
      clearNight: clearNight ?? this.clearNight,
      clouds: clouds ?? this.clouds,
      rain: rain ?? this.rain,
      drizzle: drizzle ?? this.drizzle,
      thunder: thunder ?? this.thunder,
      snow: snow ?? this.snow,
      atmosphere: atmosphere ?? this.atmosphere,
    );
  }

  @override
  ConditionColors lerp(
    covariant ThemeExtension<ConditionColors>? other,
    double t,
  ) {
    if (other is! ConditionColors) return this;
    return ConditionColors(
      clearDay: ConditionTint.lerp(clearDay, other.clearDay, t),
      clearNight: ConditionTint.lerp(clearNight, other.clearNight, t),
      clouds: ConditionTint.lerp(clouds, other.clouds, t),
      rain: ConditionTint.lerp(rain, other.rain, t),
      drizzle: ConditionTint.lerp(drizzle, other.drizzle, t),
      thunder: ConditionTint.lerp(thunder, other.thunder, t),
      snow: ConditionTint.lerp(snow, other.snow, t),
      atmosphere: ConditionTint.lerp(atmosphere, other.atmosphere, t),
    );
  }
}
