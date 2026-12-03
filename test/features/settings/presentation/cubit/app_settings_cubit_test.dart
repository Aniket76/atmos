import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:weather_app/core/error/failures.dart';
import 'package:weather_app/core/error/result.dart';
import 'package:weather_app/core/utils/units.dart';
import 'package:weather_app/features/settings/domain/entities/app_language.dart';
import 'package:weather_app/features/settings/domain/entities/app_settings.dart';
import 'package:weather_app/features/settings/domain/entities/app_theme_mode.dart';
import 'package:weather_app/features/settings/domain/usecases/update_locale_use_case.dart';
import 'package:weather_app/features/settings/domain/usecases/update_theme_mode_use_case.dart';
import 'package:weather_app/features/settings/domain/usecases/update_units_use_case.dart';
import 'package:weather_app/features/settings/presentation/cubit/app_settings_cubit.dart';

class _MockUpdateUnits extends Mock implements UpdateUnits;

class _MockUpdateThemeMode extends Mock implements UpdateThemeMode;

class _MockUpdateLocale extends Mock implements UpdateLocale;

void main() {
  const saved = AppSettings(
    units: Units.imperial,
    themeMode: AppThemeMode.dark,
    language: AppLanguage.hi,
  );
  const ok = Result<void>.success(null);
  const failed = Result<void>.err(Failure.cache());

  late _MockUpdateUnits updateUnits;
  late _MockUpdateThemeMode updateThemeMode;
  late _MockUpdateLocale updateLocale;

  setUpAll(() {
    registerFallbackValue(Units.metric);
    registerFallbackValue(AppThemeMode.system);
    registerFallbackValue(AppLanguage.en);
  });

  setUp(() {
    updateUnits = _MockUpdateUnits();
    updateThemeMode = _MockUpdateThemeMode();
    updateLocale = _MockUpdateLocale();
    when(() => updateUnits(any())).thenAnswer((_) async => ok);
    when(() => updateThemeMode(any())).thenAnswer((_) async => ok);
    when(() => updateLocale(any())).thenAnswer((_) async => ok);
  });

  AppSettingsCubit build([AppSettings initial = AppSettings.defaults]) =>
      AppSettingsCubit(initial, updateUnits, updateThemeMode, updateLocale);

  group('AppSettingsCubit', () {
    test('initial state equals the settings passed in', () async {
      final cubit = build(saved);

      expect(cubit.state, saved);
      await cubit.close();
    });

    blocTest<AppSettingsCubit, AppSettings>(
      'starts with the settings it was given and emits nothing',
      build: () => build(saved),
      expect: () => <AppSettings>[],
    );

    group('unitsChanged', () {
      blocTest<AppSettingsCubit, AppSettings>(
        'emits imperial at once and saves it through UpdateUnits',
        build: build,
        act: (cubit) => cubit.unitsChanged(Units.imperial),
        expect: () => [AppSettings.defaults.copyWith(units: Units.imperial)],
        verify: (_) => verify(() => updateUnits(Units.imperial)).called(1),
      );

      blocTest<AppSettingsCubit, AppSettings>(
        'emits nothing and saves nothing when the same units are picked',
        build: build,
        act: (cubit) => cubit.unitsChanged(Units.metric),
        expect: () => <AppSettings>[],
        verify: (_) => verifyNever(() => updateUnits(any())),
      );

      blocTest<AppSettingsCubit, AppSettings>(
        'keeps the new units when saving fails',
        setUp: () =>
            when(() => updateUnits(any())).thenAnswer((_) async => failed),
        build: build,
        act: (cubit) => cubit.unitsChanged(Units.imperial),
        expect: () => [AppSettings.defaults.copyWith(units: Units.imperial)],
      );

      blocTest<AppSettingsCubit, AppSettings>(
        'emits and saves each of two quick changes in order',
        build: build,
        act: (cubit) {
          unawaited(cubit.unitsChanged(Units.imperial));
          return cubit.unitsChanged(Units.metric);
        },
        expect: () => [
          AppSettings.defaults.copyWith(units: Units.imperial),
          AppSettings.defaults,
        ],
        verify: (_) => verifyInOrder([
          () => updateUnits(Units.imperial),
          () => updateUnits(Units.metric),
        ]),
      );
    });

    group('themeModeChanged', () {
      blocTest<AppSettingsCubit, AppSettings>(
        'emits dark at once and saves it through UpdateThemeMode',
        build: build,
        act: (cubit) => cubit.themeModeChanged(AppThemeMode.dark),
        expect: () => [
          AppSettings.defaults.copyWith(themeMode: AppThemeMode.dark),
        ],
        verify: (_) =>
            verify(() => updateThemeMode(AppThemeMode.dark)).called(1),
      );

      blocTest<AppSettingsCubit, AppSettings>(
        'emits nothing when the same theme is picked',
        build: build,
        act: (cubit) => cubit.themeModeChanged(AppThemeMode.system),
        expect: () => <AppSettings>[],
        verify: (_) => verifyNever(() => updateThemeMode(any())),
      );

      blocTest<AppSettingsCubit, AppSettings>(
        'keeps the new theme when saving fails',
        setUp: () =>
            when(() => updateThemeMode(any())).thenAnswer((_) async => failed),
        build: build,
        act: (cubit) => cubit.themeModeChanged(AppThemeMode.light),
        expect: () => [
          AppSettings.defaults.copyWith(themeMode: AppThemeMode.light),
        ],
      );
    });

    group('languageChanged', () {
      blocTest<AppSettingsCubit, AppSettings>(
        'saves the device language explicitly when language was null',
        build: build,
        act: (cubit) => cubit.languageChanged(AppLanguage.hi),
        expect: () => [AppSettings.defaults.copyWith(language: AppLanguage.hi)],
        verify: (_) => verify(() => updateLocale(AppLanguage.hi)).called(1),
      );

      blocTest<AppSettingsCubit, AppSettings>(
        'emits nothing when the same language is picked',
        build: () => build(saved),
        act: (cubit) => cubit.languageChanged(AppLanguage.hi),
        expect: () => <AppSettings>[],
        verify: (_) => verifyNever(() => updateLocale(any())),
      );

      blocTest<AppSettingsCubit, AppSettings>(
        'keeps the new language when saving fails',
        setUp: () =>
            when(() => updateLocale(any())).thenAnswer((_) async => failed),
        build: build,
        act: (cubit) => cubit.languageChanged(AppLanguage.en),
        expect: () => [AppSettings.defaults.copyWith(language: AppLanguage.en)],
      );
    });
  });
}
