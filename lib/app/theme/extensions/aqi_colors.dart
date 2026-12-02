import 'package:flutter/material.dart';
import 'package:weather_app/app/theme/tokens/app_palette.dart';

/// The Air Quality Index scale, AQI 1 (good) to 5 (very poor)
/// (DESIGN.md §3.3). Read via `context.aqi`.
///
/// Lightness steps down as AQI worsens so the scale reads without hue, and
/// the label is always printed beside the colour.
@immutable
class AqiColors extends ThemeExtension<AqiColors> {
  /// Creates a full scale. Use [light] or [dark] instead of building one by
  /// hand.
  const new({
    required this.good,
    required this.fair,
    required this.moderate,
    required this.poor,
    required this.veryPoor,
    required this.onGood,
    required this.onFair,
    required this.onModerate,
    required this.onPoor,
    required this.onVeryPoor,
  });

  /// Light theme scale.
  static const light = AqiColors(
    good: AppPalette.aqi1Light,
    fair: AppPalette.aqi2Light,
    moderate: AppPalette.aqi3Light,
    poor: AppPalette.aqi4Light,
    veryPoor: AppPalette.aqi5Light,
    onGood: AppPalette.onAqiLight,
    onFair: AppPalette.onAqiLight,
    onModerate: AppPalette.onAqiLight,
    onPoor: AppPalette.onAqiLight,
    onVeryPoor: AppPalette.onAqiDark,
  );

  /// Dark theme scale. Text colours match light: they are chosen per swatch,
  /// not per theme.
  static const dark = AqiColors(
    good: AppPalette.aqi1Dark,
    fair: AppPalette.aqi2Dark,
    moderate: AppPalette.aqi3Dark,
    poor: AppPalette.aqi4Dark,
    veryPoor: AppPalette.aqi5Dark,
    onGood: AppPalette.onAqiLight,
    onFair: AppPalette.onAqiLight,
    onModerate: AppPalette.onAqiLight,
    onPoor: AppPalette.onAqiLight,
    onVeryPoor: AppPalette.onAqiDark,
  );

  /// AQI 1.
  final Color good;

  /// AQI 2.
  final Color fair;

  /// AQI 3.
  final Color moderate;

  /// AQI 4.
  final Color poor;

  /// AQI 5.
  final Color veryPoor;

  /// Text on [good].
  final Color onGood;

  /// Text on [fair].
  final Color onFair;

  /// Text on [moderate].
  final Color onModerate;

  /// Text on [poor].
  final Color onPoor;

  /// Text on [veryPoor].
  final Color onVeryPoor;

  /// Swatch for an OpenWeather AQI [index] from 1 to 5.
  ///
  /// Throws an [ArgumentError] outside 1–5: the API never returns other
  /// values, so one would mean a mapping bug upstream.
  Color backgroundFor(int index) {
    return switch (index) {
      1 => good,
      2 => fair,
      3 => moderate,
      4 => poor,
      5 => veryPoor,
      _ => throw ArgumentError.value(index, 'index', 'AQI must be 1–5'),
    };
  }

  /// Text colour on [backgroundFor] the same [index].
  ///
  /// Throws an [ArgumentError] outside 1–5.
  Color foregroundFor(int index) {
    return switch (index) {
      1 => onGood,
      2 => onFair,
      3 => onModerate,
      4 => onPoor,
      5 => onVeryPoor,
      _ => throw ArgumentError.value(index, 'index', 'AQI must be 1–5'),
    };
  }

  @override
  AqiColors copyWith({
    Color? good,
    Color? fair,
    Color? moderate,
    Color? poor,
    Color? veryPoor,
    Color? onGood,
    Color? onFair,
    Color? onModerate,
    Color? onPoor,
    Color? onVeryPoor,
  }) {
    return AqiColors(
      good: good ?? this.good,
      fair: fair ?? this.fair,
      moderate: moderate ?? this.moderate,
      poor: poor ?? this.poor,
      veryPoor: veryPoor ?? this.veryPoor,
      onGood: onGood ?? this.onGood,
      onFair: onFair ?? this.onFair,
      onModerate: onModerate ?? this.onModerate,
      onPoor: onPoor ?? this.onPoor,
      onVeryPoor: onVeryPoor ?? this.onVeryPoor,
    );
  }

  @override
  AqiColors lerp(covariant ThemeExtension<AqiColors>? other, double t) {
    if (other is! AqiColors) return this;
    return AqiColors(
      good: Color.lerp(good, other.good, t)!,
      fair: Color.lerp(fair, other.fair, t)!,
      moderate: Color.lerp(moderate, other.moderate, t)!,
      poor: Color.lerp(poor, other.poor, t)!,
      veryPoor: Color.lerp(veryPoor, other.veryPoor, t)!,
      onGood: Color.lerp(onGood, other.onGood, t)!,
      onFair: Color.lerp(onFair, other.onFair, t)!,
      onModerate: Color.lerp(onModerate, other.onModerate, t)!,
      onPoor: Color.lerp(onPoor, other.onPoor, t)!,
      onVeryPoor: Color.lerp(onVeryPoor, other.onVeryPoor, t)!,
    );
  }
}
