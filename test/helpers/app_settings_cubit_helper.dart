import 'package:flutter_test/flutter_test.dart';
import 'package:weather_app/core/error/result.dart';
import 'package:weather_app/core/utils/units.dart';
import 'package:weather_app/features/settings/domain/entities/app_language.dart';
import 'package:weather_app/features/settings/domain/entities/app_settings.dart';
import 'package:weather_app/features/settings/domain/entities/app_theme_mode.dart';
import 'package:weather_app/features/settings/domain/usecases/update_locale_use_case.dart';
import 'package:weather_app/features/settings/domain/usecases/update_theme_mode_use_case.dart';
import 'package:weather_app/features/settings/domain/usecases/update_units_use_case.dart';
import 'package:weather_app/features/settings/presentation/cubit/app_settings_cubit.dart';

/// An [AppSettingsCubit] whose saves always succeed, for widget tests that
/// need the real cubit (units and language re-render) without storage.
AppSettingsCubit testAppSettingsCubit([
  AppSettings initial = AppSettings.defaults,
]) => AppSettingsCubit(
  initial,
  _SavingUpdateUnits(),
  _SavingUpdateThemeMode(),
  _SavingUpdateLocale(),
);

class _SavingUpdateUnits extends Fake implements UpdateUnits {
  @override
  Future<Result<void>> call(Units units) async =>
      const Result<void>.success(null);
}

class _SavingUpdateThemeMode extends Fake implements UpdateThemeMode {
  @override
  Future<Result<void>> call(AppThemeMode mode) async =>
      const Result<void>.success(null);
}

class _SavingUpdateLocale extends Fake implements UpdateLocale {
  @override
  Future<Result<void>> call(AppLanguage language) async =>
      const Result<void>.success(null);
}
