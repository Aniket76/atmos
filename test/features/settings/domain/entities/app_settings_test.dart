import 'package:flutter_test/flutter_test.dart';
import 'package:weather_app/features/settings/domain/entities/app_language.dart';
import 'package:weather_app/features/settings/domain/entities/app_settings.dart';
import 'package:weather_app/features/settings/domain/entities/app_theme_mode.dart';
import 'package:weather_app/features/settings/domain/entities/units.dart';

void main() {
  group('AppSettings', () {
    test('defaults are metric, system theme and the device language', () {
      expect(AppSettings.defaults.units, Units.metric);
      expect(AppSettings.defaults.themeMode, AppThemeMode.system);
      expect(AppSettings.defaults.language, isNull);
    });

    test('two settings with the same values are equal', () {
      expect(
        const AppSettings(
          units: Units.imperial,
          themeMode: AppThemeMode.dark,
          language: AppLanguage.hi,
        ),
        const AppSettings(
          units: Units.imperial,
          themeMode: AppThemeMode.dark,
          language: AppLanguage.hi,
        ),
      );
      expect(
        AppSettings.defaults,
        isNot(AppSettings.defaults.copyWith(language: AppLanguage.en)),
      );
    });

    test('copyWith changes one field and keeps the others', () {
      final changed = AppSettings.defaults.copyWith(
        themeMode: AppThemeMode.light,
      );

      expect(changed.themeMode, AppThemeMode.light);
      expect(changed.units, Units.metric);
      expect(changed.language, isNull);
    });
  });
}
