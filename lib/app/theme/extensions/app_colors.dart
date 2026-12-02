import 'package:flutter/material.dart';
import 'package:weather_app/app/theme/tokens/app_palette.dart';

/// Atmos base colours that have no [ColorScheme] slot (DESIGN.md §4.2).
///
/// Everything else (`bg`, `surface`, `ink`, `primary`, `danger`, …) is read
/// from `Theme.of(context).colorScheme`. Read this via `context.colors`.
@immutable
class AppColors extends ThemeExtension<AppColors> {
  /// Creates a set of base colours. Use [light] or [dark] instead of building
  /// one by hand.
  const new({
    required this.inkFaint,
    required this.sun,
    required this.rain,
    required this.success,
    required this.warning,
    required this.offline,
    required this.onOffline,
    required this.devRibbon,
    required this.onDevRibbon,
  });

  /// Light theme values.
  static const light = AppColors(
    inkFaint: AppPalette.inkFaintLight,
    sun: AppPalette.sunLight,
    rain: AppPalette.rainLight,
    success: AppPalette.successLight,
    warning: AppPalette.warningLight,
    offline: AppPalette.offlineLight,
    onOffline: AppPalette.onOfflineLight,
    devRibbon: AppPalette.devRibbon,
    onDevRibbon: AppPalette.onDevRibbon,
  );

  /// Dark theme values.
  static const dark = AppColors(
    inkFaint: AppPalette.inkFaintDark,
    sun: AppPalette.sunDark,
    rain: AppPalette.rainDark,
    success: AppPalette.successDark,
    warning: AppPalette.warningDark,
    offline: AppPalette.offlineDark,
    onOffline: AppPalette.onOfflineDark,
    devRibbon: AppPalette.devRibbon,
    onDevRibbon: AppPalette.onDevRibbon,
  );

  /// Tertiary text: timestamps, drag handles.
  final Color inkFaint;

  /// Sun glyph accents and the favourite star fill. Never for text.
  final Color sun;

  /// Chance-of-rain text and drop icon.
  final Color rain;

  /// Positive status text.
  final Color success;

  /// Stale-data label, favourites limit, caution text.
  final Color warning;

  /// Offline banner background.
  final Color offline;

  /// Text and icons on [offline].
  final Color onOffline;

  /// DEV flavor ribbon background.
  final Color devRibbon;

  /// Text on [devRibbon].
  final Color onDevRibbon;

  @override
  AppColors copyWith({
    Color? inkFaint,
    Color? sun,
    Color? rain,
    Color? success,
    Color? warning,
    Color? offline,
    Color? onOffline,
    Color? devRibbon,
    Color? onDevRibbon,
  }) {
    return AppColors(
      inkFaint: inkFaint ?? this.inkFaint,
      sun: sun ?? this.sun,
      rain: rain ?? this.rain,
      success: success ?? this.success,
      warning: warning ?? this.warning,
      offline: offline ?? this.offline,
      onOffline: onOffline ?? this.onOffline,
      devRibbon: devRibbon ?? this.devRibbon,
      onDevRibbon: onDevRibbon ?? this.onDevRibbon,
    );
  }

  @override
  AppColors lerp(covariant ThemeExtension<AppColors>? other, double t) {
    if (other is! AppColors) return this;
    return AppColors(
      inkFaint: Color.lerp(inkFaint, other.inkFaint, t)!,
      sun: Color.lerp(sun, other.sun, t)!,
      rain: Color.lerp(rain, other.rain, t)!,
      success: Color.lerp(success, other.success, t)!,
      warning: Color.lerp(warning, other.warning, t)!,
      offline: Color.lerp(offline, other.offline, t)!,
      onOffline: Color.lerp(onOffline, other.onOffline, t)!,
      devRibbon: Color.lerp(devRibbon, other.devRibbon, t)!,
      onDevRibbon: Color.lerp(onDevRibbon, other.onDevRibbon, t)!,
    );
  }
}
