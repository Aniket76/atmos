import 'package:bloc/bloc.dart';
import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:injectable/injectable.dart';
import 'package:weather_app/core/error/failures.dart';
import 'package:weather_app/core/error/result.dart';
import 'package:weather_app/core/location/coordinates.dart';
import 'package:weather_app/core/utils/clock.dart';
import 'package:weather_app/features/location/domain/entities/city.dart';
import 'package:weather_app/features/location/domain/usecases/get_city_from_coordinates_use_case.dart';
import 'package:weather_app/features/location/domain/usecases/open_app_settings_use_case.dart';
import 'package:weather_app/features/location/domain/usecases/open_location_settings_use_case.dart';
import 'package:weather_app/features/location/domain/usecases/request_location_permission_use_case.dart';
import 'package:weather_app/features/settings/domain/usecases/set_home_city_use_case.dart';
import 'package:weather_app/features/weather/domain/entities/location_source.dart';
import 'package:weather_app/features/weather/domain/entities/weather_bundle.dart';
import 'package:weather_app/features/weather/domain/usecases/fetch_weather_use_case.dart';
import 'package:weather_app/features/weather/domain/usecases/get_cached_weather_use_case.dart';
import 'package:weather_app/features/weather/domain/usecases/resolve_weather_location_use_case.dart';
import 'package:weather_app/features/weather/presentation/bloc/weather_event.dart';
import 'package:weather_app/features/weather/presentation/bloc/weather_state.dart';

/// Loads the weather for Home (F3).
///
/// Cache first, then network (D1): a saved bundle shows at once while the
/// fresh one loads. A newer `requested` replaces one still running
/// (`restartable`), and a second pull to refresh while one runs is dropped
/// (`droppable`). Units and language are not handled here: they only change
/// formatting (D2, D3).
@injectable
class WeatherBloc extends Bloc<WeatherEvent, WeatherState> {
  /// Creates the Bloc on its use cases. [_clock] gives each state its `now`.
  new(
    this._resolveLocation,
    this._getCachedWeather,
    this._getCityFromCoordinates,
    this._fetchWeather,
    this._requestLocationPermission,
    this._setHomeCity,
    this._openAppSettings,
    this._openLocationSettings,
    this._clock,
  ) : super(const WeatherState.initial()) {
    on<WeatherRequested>(_onRequested, transformer: restartable());
    on<WeatherRefreshed>(_onRefreshed, transformer: droppable());
    on<WeatherLocationAccessRequested>(
      _onLocationAccess,
      transformer: droppable(),
    );
    on<WeatherHomeCityPicked>(_onHomeCityPicked);
    on<WeatherAppSettingsRequested>((_, _) async {
      await _openAppSettings();
    });
    on<WeatherLocationSettingsRequested>((_, _) async {
      await _openLocationSettings();
    });
  }

  final ResolveWeatherLocation _resolveLocation;
  final GetCachedWeather _getCachedWeather;
  final GetCityFromCoordinates _getCityFromCoordinates;
  final FetchWeather _fetchWeather;
  final RequestLocationPermission _requestLocationPermission;
  final SetHomeCity _setHomeCity;
  final OpenAppSettings _openAppSettings;
  final OpenLocationSettings _openLocationSettings;
  final Clock _clock;

  Future<void> _onRequested(
    WeatherRequested event,
    Emitter<WeatherState> emit,
  ) async {
    emit(const WeatherState.loading());
    await _load(emit, onScreen: null, showCache: true);
  }

  Future<void> _onRefreshed(
    WeatherRefreshed event,
    Emitter<WeatherState> emit,
  ) async {
    switch (state) {
      case WeatherLoaded(:final bundle) && final current:
        emit(
          current.copyWith(
            isRefreshing: true,
            refreshFailure: null,
            now: _clock.now(),
          ),
        );
        await _load(emit, onScreen: bundle, showCache: false);
      case WeatherInitial() ||
          WeatherLoading() ||
          WeatherNoLocation() ||
          WeatherError():
        return;
    }
  }

  /// The shared load pipeline. [onScreen] is the content to keep when
  /// something fails, and [showCache] says whether to show the cached bundle
  /// while the fetch runs (not on a refresh: content is already showing).
  Future<void> _load(
    Emitter<WeatherState> emit, {
    required WeatherBundle? onScreen,
    required bool showCache,
  }) async {
    final WeatherBundle? cached;
    final City target;
    switch (await _resolveLocation()) {
      case NoLocation():
        emit(const WeatherState.noLocation());
        return;
      case HomeCityLocation(:final city):
        cached = _cacheOrNull(
          await _getCachedWeather(Coordinates(lat: city.lat, lon: city.lon)),
        );
        target = city;
      case DeviceLocation(:final coordinates):
        cached = _cacheOrNull(await _getCachedWeather(coordinates));
        // A cached name saves a geocoding call on every start.
        final cachedCity = cached?.city;
        if (cachedCity != null) {
          target = cachedCity.copyWith(
            lat: coordinates.lat,
            lon: coordinates.lon,
          );
        } else {
          switch (await _getCityFromCoordinates(coordinates)) {
            case Success(:final value):
              target = value.copyWith(
                lat: coordinates.lat,
                lon: coordinates.lon,
              );
            case Err(:final failure):
              _fail(emit, failure, fallback: onScreen);
              return;
          }
        }
    }

    if (showCache && cached != null) {
      emit(
        WeatherState.loaded(
          bundle: cached,
          now: _clock.now(),
          isRefreshing: true,
        ),
      );
    }

    switch (await _fetchWeather(target)) {
      case Success(:final value):
        emit(WeatherState.loaded(bundle: value, now: _clock.now()));
      case Err(:final failure):
        _fail(emit, failure, fallback: (showCache ? cached : null) ?? onScreen);
    }
  }

  /// A cache failure is a miss: the fetch still runs.
  WeatherBundle? _cacheOrNull(Result<WeatherBundle?> result) =>
      switch (result) {
        Success(:final value) => value,
        Err() => null,
      };

  /// Keeps [fallback] on screen with the failure, or shows the error when
  /// there is nothing to keep.
  void _fail(
    Emitter<WeatherState> emit,
    Failure failure, {
    required WeatherBundle? fallback,
  }) {
    if (fallback == null) {
      emit(WeatherState.error(failure));
      return;
    }
    final now = _clock.now();
    emit(
      WeatherState.loaded(
        bundle: fallback.restampedAt(now),
        now: now,
        refreshFailure: failure,
      ),
    );
  }

  Future<void> _onLocationAccess(
    WeatherLocationAccessRequested event,
    Emitter<WeatherState> emit,
  ) async {
    switch (state) {
      case WeatherNoLocation():
        break;
      case WeatherInitial() ||
          WeatherLoading() ||
          WeatherLoaded() ||
          WeatherError():
        return;
    }
    emit(const WeatherState.noLocation(isRequesting: true));

    switch (await _requestLocationPermission()) {
      case Success():
        add(const WeatherEvent.requested());
      case Err(:final failure):
        emit(switch (failure) {
          LocationPermanentlyDeniedFailure() ||
          LocationServiceDisabledFailure() => WeatherState.noLocation(
            blockedBy: failure,
          ),
          LocationPermissionDeniedFailure() ||
          NetworkFailure() ||
          ServerFailure() ||
          UnauthorizedFailure() ||
          NotFoundFailure() ||
          RateLimitFailure() ||
          CacheFailure() ||
          UnknownFailure() => const WeatherState.noLocation(),
        });
    }
  }

  Future<void> _onHomeCityPicked(
    WeatherHomeCityPicked event,
    Emitter<WeatherState> emit,
  ) async {
    // The result is ignored: the in-memory value still reads back this
    // session, as in onboarding.
    await _setHomeCity(event.city);
    add(const WeatherEvent.requested());
  }
}
