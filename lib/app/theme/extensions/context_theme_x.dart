import 'package:flutter/material.dart';
import 'package:weather_app/app/theme/extensions/app_colors.dart';
import 'package:weather_app/app/theme/extensions/app_shadows.dart';
import 'package:weather_app/app/theme/extensions/aqi_colors.dart';
import 'package:weather_app/app/theme/extensions/condition_colors.dart';

/// Short access to the Atmos theme from widgets.
///
/// The extensions are always registered by `AppTheme.light()` and
/// `AppTheme.dark()`, so a missing one is a setup bug and fails loudly.
extension ContextThemeX on BuildContext {
  /// Base colours with no `ColorScheme` slot (`sun`, `warning`, `offline`, …).
  AppColors get colors => Theme.of(this).extension<AppColors>()!;

  /// Condition hero tints.
  ConditionColors get conditions =>
      Theme.of(this).extension<ConditionColors>()!;

  /// AQI 1–5 swatches.
  AqiColors get aqi => Theme.of(this).extension<AqiColors>()!;

  /// Float and sheet shadows.
  AppShadows get shadows => Theme.of(this).extension<AppShadows>()!;

  /// The Atmos text theme.
  TextTheme get text => Theme.of(this).textTheme;
}
