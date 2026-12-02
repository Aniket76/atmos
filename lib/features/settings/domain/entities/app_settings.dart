import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:weather_app/features/settings/domain/entities/app_language.dart';
import 'package:weather_app/features/settings/domain/entities/app_theme_mode.dart';
import 'package:weather_app/features/settings/domain/entities/units.dart';

part 'app_settings.freezed.dart';

/// The user's saved app-wide preferences.
///
/// Loaded before the first frame (F1), so the theme and language never
/// flicker.
@freezed
abstract class AppSettings with _$AppSettings {
  /// Creates settings with the given [units], [themeMode] and [language].
  const factory({
    required Units units,
    required AppThemeMode themeMode,
    AppLanguage? language,
  }) = _AppSettings;

  /// What a fresh install uses. A null `language` follows the device.
  static const defaults = AppSettings(
    units: Units.metric,
    themeMode: AppThemeMode.system,
  );
}
