import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:weather_app/features/settings/domain/entities/app_language.dart';
import 'package:weather_app/features/settings/domain/entities/app_settings.dart';
import 'package:weather_app/features/settings/domain/entities/app_theme_mode.dart';
import 'package:weather_app/features/settings/domain/entities/units.dart';
import 'package:weather_app/features/settings/presentation/cubit/app_settings_cubit.dart';

void main() {
  const saved = AppSettings(
    units: Units.imperial,
    themeMode: AppThemeMode.dark,
    language: AppLanguage.hi,
  );

  group('AppSettingsCubit', () {
    test('initial state equals the settings passed in', () async {
      final cubit = AppSettingsCubit(saved);

      expect(cubit.state, saved);
      await cubit.close();
    });

    blocTest<AppSettingsCubit, AppSettings>(
      'starts with the settings it was given and emits nothing',
      build: () => AppSettingsCubit(saved),
      expect: () => <AppSettings>[],
    );
  });
}
