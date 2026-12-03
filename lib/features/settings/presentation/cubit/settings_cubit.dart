import 'package:bloc/bloc.dart';
import 'package:injectable/injectable.dart';
import 'package:weather_app/core/error/result.dart';
import 'package:weather_app/features/location/domain/entities/city.dart';
import 'package:weather_app/features/settings/domain/usecases/get_home_city_use_case.dart';
import 'package:weather_app/features/settings/domain/usecases/set_home_city_use_case.dart';
import 'package:weather_app/features/settings/presentation/cubit/settings_state.dart';
// Presentation may use another feature's domain (never its data or
// presentation).
import 'package:weather_app/features/weather/domain/usecases/clear_weather_cache_use_case.dart';

/// The Settings page's own state: the home city tile and the dev-only Clear
/// cache (F8). App-wide preferences live in `AppSettingsCubit`.
@injectable
class SettingsCubit extends Cubit<SettingsState> {
  /// Creates the cubit on the use cases it needs.
  new(this._getHomeCity, this._setHomeCity, this._clearWeatherCache)
    : super(const SettingsState());

  final GetHomeCity _getHomeCity;
  final SetHomeCity _setHomeCity;
  final ClearWeatherCache _clearWeatherCache;

  /// Reads the saved home city for the first time.
  Future<void> start() => _load();

  /// Reads the home city again, because Home or onboarding may have changed
  /// it. Emits nothing when the value is the same.
  Future<void> homeCityReloaded() => _load();

  /// Saves [city] as the home city and shows it.
  ///
  /// When the save fails the tile shows what reads back, which is [city] for
  /// the rest of this session (the preferences keep it in memory).
  Future<void> homeCityPicked(City city) async {
    switch (await _setHomeCity(city)) {
      case Success():
        if (isClosed) return;
        emit(state.copyWith(homeCity: city, notice: null));
      case Err(:final failure):
        final readBack = await _read();
        if (isClosed) return;
        _emitNotice(
          SettingsNotice.failed(failure),
          state.copyWith(homeCity: readBack),
        );
    }
  }

  /// Deletes the cached weather (dev flavor). A second request while one runs
  /// is ignored.
  Future<void> clearCacheRequested() async {
    if (state.isClearingCache) return;
    emit(state.copyWith(isClearingCache: true, notice: null));
    final result = await _clearWeatherCache();
    if (isClosed) return;
    switch (result) {
      case Success():
        _emitNotice(
          const SettingsNotice.cacheCleared(),
          state.copyWith(isClearingCache: false),
        );
      case Err(:final failure):
        _emitNotice(
          SettingsNotice.failed(failure),
          state.copyWith(isClearingCache: false),
        );
    }
  }

  Future<void> _load() async {
    final city = await _read();
    if (isClosed) return;
    emit(state.copyWith(homeCity: city, isHomeCityLoaded: true, notice: null));
  }

  // An unreadable value is treated as none: the data source already logs a
  // damaged one, so there is nothing to show.
  Future<City?> _read() async => switch (await _getHomeCity()) {
    Success(:final value) => value,
    Err() => null,
  };

  // The page shows a notice when it changes, so an identical repeat needs a
  // cleared state in between. [next] is the state to show it with.
  void _emitNotice(SettingsNotice notice, SettingsState next) {
    if (state.notice == notice) {
      emit(next.copyWith(notice: null));
    }
    emit(next.copyWith(notice: notice));
  }
}
