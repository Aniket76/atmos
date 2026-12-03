import 'package:bloc/bloc.dart';
import 'package:injectable/injectable.dart';
import 'package:weather_app/core/utils/units.dart';
import 'package:weather_app/features/settings/domain/entities/app_language.dart';
import 'package:weather_app/features/settings/domain/entities/app_settings.dart';
import 'package:weather_app/features/settings/domain/entities/app_theme_mode.dart';
import 'package:weather_app/features/settings/domain/usecases/update_locale_use_case.dart';
import 'package:weather_app/features/settings/domain/usecases/update_theme_mode_use_case.dart';
import 'package:weather_app/features/settings/domain/usecases/update_units_use_case.dart';

/// App-wide theme, units and language.
///
/// The state is the [AppSettings] entity. It starts from the settings that
/// `bootstrap` loaded before `runApp`, so the first frame already has the
/// saved theme and language (F1).
///
/// Each change is emitted at once, so every formatter and string re-renders on
/// the next frame, and then saved. It never touches weather use cases: units
/// and language are presentation-only (D2, D3).
@injectable
class AppSettingsCubit extends Cubit<AppSettings> {
  /// Creates the cubit with the [initialState] settings loaded at start-up.
  new(
    @factoryParam super.initialState,
    this._updateUnits,
    this._updateThemeMode,
    this._updateLocale,
  );

  final UpdateUnits _updateUnits;
  final UpdateThemeMode _updateThemeMode;
  final UpdateLocale _updateLocale;

  /// Switches the app to [units] and saves it. Picking the current units does
  /// nothing.
  Future<void> unitsChanged(Units units) async {
    if (units == state.units) return;
    emit(state.copyWith(units: units));
    // An Err keeps the new value: it is live for this session, and the
    // repository has logged the failed write.
    await _updateUnits(units);
  }

  /// Switches the app to [mode] and saves it. Picking the current theme does
  /// nothing.
  Future<void> themeModeChanged(AppThemeMode mode) async {
    if (mode == state.themeMode) return;
    emit(state.copyWith(themeMode: mode));
    await _updateThemeMode(mode);
  }

  /// Switches the app to [language] and saves it.
  ///
  /// A null saved language counts as different, so picking the device's
  /// language saves it explicitly and the app stops following the device.
  Future<void> languageChanged(AppLanguage language) async {
    if (language == state.language) return;
    emit(state.copyWith(language: language));
    await _updateLocale(language);
  }
}
