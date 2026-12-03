// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format width=80

// **************************************************************************
// InjectableConfigGenerator
// **************************************************************************

// ignore_for_file: type=lint
// coverage:ignore-file

// ignore_for_file: no_leading_underscores_for_library_prefixes

import 'package:connectivity_plus/connectivity_plus.dart' as _i895;
import 'package:dio/dio.dart' as _i361;
import 'package:geolocator/geolocator.dart' as _i699;
import 'package:get_it/get_it.dart' as _i174;
import 'package:injectable/injectable.dart' as _i526;
import 'package:shared_preferences/shared_preferences.dart' as _i460;
import 'package:talker_flutter/talker_flutter.dart' as _i207;
import 'package:weather_app/app/router/app_router.dart' as _i647;
import 'package:weather_app/app/router/guards/onboarding_guard.dart' as _i865;
import 'package:weather_app/core/config/app_config.dart' as _i411;
import 'package:weather_app/core/di/register_module.dart' as _i731;
import 'package:weather_app/core/location/geolocator_location_service.dart'
    as _i265;
import 'package:weather_app/core/location/location_service.dart' as _i858;
import 'package:weather_app/core/monitoring/app_bloc_observer.dart' as _i294;
import 'package:weather_app/core/monitoring/app_logger.dart' as _i326;
import 'package:weather_app/core/monitoring/crash_reporter.dart' as _i100;
import 'package:weather_app/core/monitoring/log_only_crash_reporter.dart'
    as _i787;
import 'package:weather_app/core/network/connectivity_network_info.dart'
    as _i160;
import 'package:weather_app/core/network/network_info.dart' as _i866;
import 'package:weather_app/core/storage/database/app_database.dart' as _i366;
import 'package:weather_app/core/storage/preferences/preferences_store.dart'
    as _i963;
import 'package:weather_app/core/utils/clock.dart' as _i178;
import 'package:weather_app/core/utils/system_clock.dart' as _i807;
import 'package:weather_app/features/connectivity/domain/usecases/watch_connectivity_use_case.dart'
    as _i989;
import 'package:weather_app/features/connectivity/presentation/cubit/connectivity_cubit.dart'
    as _i420;
import 'package:weather_app/features/favorites/data/datasources/favorites_local_data_source.dart'
    as _i952;
import 'package:weather_app/features/favorites/data/repositories/favorites_repository_impl.dart'
    as _i784;
import 'package:weather_app/features/favorites/domain/repositories/favorites_repository.dart'
    as _i173;
import 'package:weather_app/features/favorites/domain/usecases/add_favorite_use_case.dart'
    as _i541;
import 'package:weather_app/features/favorites/domain/usecases/refresh_favorites_weather_use_case.dart'
    as _i387;
import 'package:weather_app/features/favorites/domain/usecases/remove_favorite_use_case.dart'
    as _i901;
import 'package:weather_app/features/favorites/domain/usecases/reorder_favorites_use_case.dart'
    as _i740;
import 'package:weather_app/features/favorites/domain/usecases/restore_favorite_use_case.dart'
    as _i905;
import 'package:weather_app/features/favorites/domain/usecases/watch_favorites_count_use_case.dart'
    as _i233;
import 'package:weather_app/features/favorites/domain/usecases/watch_favorites_use_case.dart'
    as _i549;
import 'package:weather_app/features/favorites/domain/usecases/watch_is_favorite_use_case.dart'
    as _i695;
import 'package:weather_app/features/favorites/presentation/cubit/favorites_cubit.dart'
    as _i7;
import 'package:weather_app/features/location/data/datasources/geocoding_api.dart'
    as _i542;
import 'package:weather_app/features/location/data/datasources/geocoding_remote_data_source.dart'
    as _i646;
import 'package:weather_app/features/location/data/repositories/geocoding_repository_impl.dart'
    as _i132;
import 'package:weather_app/features/location/data/repositories/location_repository_impl.dart'
    as _i242;
import 'package:weather_app/features/location/domain/entities/city.dart'
    as _i1059;
import 'package:weather_app/features/location/domain/repositories/geocoding_repository.dart'
    as _i1006;
import 'package:weather_app/features/location/domain/repositories/location_repository.dart'
    as _i547;
import 'package:weather_app/features/location/domain/usecases/get_city_from_coordinates_use_case.dart'
    as _i92;
import 'package:weather_app/features/location/domain/usecases/get_current_position_use_case.dart'
    as _i531;
import 'package:weather_app/features/location/domain/usecases/open_app_settings_use_case.dart'
    as _i456;
import 'package:weather_app/features/location/domain/usecases/open_location_settings_use_case.dart'
    as _i711;
import 'package:weather_app/features/location/domain/usecases/request_location_permission_use_case.dart'
    as _i1015;
import 'package:weather_app/features/onboarding/data/datasources/onboarding_local_data_source.dart'
    as _i655;
import 'package:weather_app/features/onboarding/data/repositories/onboarding_repository_impl.dart'
    as _i851;
import 'package:weather_app/features/onboarding/domain/repositories/onboarding_repository.dart'
    as _i318;
import 'package:weather_app/features/onboarding/domain/usecases/complete_onboarding_use_case.dart'
    as _i119;
import 'package:weather_app/features/onboarding/domain/usecases/get_onboarding_status_use_case.dart'
    as _i192;
import 'package:weather_app/features/onboarding/presentation/cubit/onboarding_cubit.dart'
    as _i424;
import 'package:weather_app/features/search/data/datasources/recent_searches_local_data_source.dart'
    as _i888;
import 'package:weather_app/features/search/data/repositories/recent_searches_repository_impl.dart'
    as _i412;
import 'package:weather_app/features/search/domain/repositories/recent_searches_repository.dart'
    as _i459;
import 'package:weather_app/features/search/domain/usecases/clear_recent_searches_use_case.dart'
    as _i725;
import 'package:weather_app/features/search/domain/usecases/get_recent_searches_use_case.dart'
    as _i1021;
import 'package:weather_app/features/search/domain/usecases/save_recent_search_use_case.dart'
    as _i876;
import 'package:weather_app/features/search/domain/usecases/search_cities_use_case.dart'
    as _i68;
import 'package:weather_app/features/search/presentation/bloc/search_bloc.dart'
    as _i475;
import 'package:weather_app/features/settings/data/datasources/settings_local_data_source.dart'
    as _i221;
import 'package:weather_app/features/settings/data/repositories/settings_repository_impl.dart'
    as _i635;
import 'package:weather_app/features/settings/domain/entities/app_settings.dart'
    as _i845;
import 'package:weather_app/features/settings/domain/repositories/settings_repository.dart'
    as _i596;
import 'package:weather_app/features/settings/domain/usecases/get_home_city_use_case.dart'
    as _i658;
import 'package:weather_app/features/settings/domain/usecases/get_settings_use_case.dart'
    as _i697;
import 'package:weather_app/features/settings/domain/usecases/set_home_city_use_case.dart'
    as _i778;
import 'package:weather_app/features/settings/domain/usecases/update_locale_use_case.dart'
    as _i101;
import 'package:weather_app/features/settings/domain/usecases/update_theme_mode_use_case.dart'
    as _i1040;
import 'package:weather_app/features/settings/domain/usecases/update_units_use_case.dart'
    as _i491;
import 'package:weather_app/features/settings/presentation/cubit/app_settings_cubit.dart'
    as _i478;
import 'package:weather_app/features/settings/presentation/cubit/settings_cubit.dart'
    as _i97;
import 'package:weather_app/features/weather/data/datasources/weather_api.dart'
    as _i672;
import 'package:weather_app/features/weather/data/datasources/weather_local_data_source.dart'
    as _i113;
import 'package:weather_app/features/weather/data/datasources/weather_remote_data_source.dart'
    as _i355;
import 'package:weather_app/features/weather/data/repositories/weather_repository_impl.dart'
    as _i530;
import 'package:weather_app/features/weather/domain/repositories/weather_repository.dart'
    as _i504;
import 'package:weather_app/features/weather/domain/usecases/aggregate_daily_forecast_use_case.dart'
    as _i9;
import 'package:weather_app/features/weather/domain/usecases/clear_weather_cache_use_case.dart'
    as _i745;
import 'package:weather_app/features/weather/domain/usecases/fetch_weather_use_case.dart'
    as _i641;
import 'package:weather_app/features/weather/domain/usecases/get_cached_weather_use_case.dart'
    as _i91;
import 'package:weather_app/features/weather/domain/usecases/resolve_weather_location_use_case.dart'
    as _i41;
import 'package:weather_app/features/weather/presentation/bloc/weather_bloc.dart'
    as _i950;
import 'package:weather_app/features/weather/presentation/bloc/weather_target.dart'
    as _i203;
import 'package:weather_app/features/weather/presentation/cubit/favorite_toggle_cubit.dart'
    as _i880;

extension GetItInjectableX on _i174.GetIt {
  // initializes the registration of main-scope dependencies inside of GetIt
  Future<_i174.GetIt> init({
    String? environment,
    _i526.EnvironmentFilter? environmentFilter,
  }) async {
    final gh = _i526.GetItHelper(this, environment, environmentFilter);
    final registerModule = _$RegisterModule();
    gh.factory<_i9.AggregateDailyForecast>(
      () => const _i9.AggregateDailyForecast(),
    );
    await gh.singletonAsync<_i460.SharedPreferencesWithCache>(
      () => registerModule.preferences(),
      preResolve: true,
    );
    gh.lazySingleton<_i895.Connectivity>(() => registerModule.connectivity);
    gh.lazySingleton<_i699.GeolocatorPlatform>(() => registerModule.geolocator);
    gh.lazySingleton<_i366.AppDatabase>(
      () => _i366.AppDatabase.open(),
      dispose: (i) => i.close(),
    );
    gh.lazySingleton<_i952.FavoritesLocalDataSource>(
      () => _i952.FavoritesLocalDataSource(gh<_i366.AppDatabase>()),
    );
    gh.lazySingleton<_i888.RecentSearchesLocalDataSource>(
      () => _i888.RecentSearchesLocalDataSource(gh<_i366.AppDatabase>()),
    );
    gh.lazySingleton<_i113.WeatherLocalDataSource>(
      () => _i113.WeatherLocalDataSource(gh<_i366.AppDatabase>()),
    );
    gh.lazySingleton<_i178.Clock>(() => const _i807.SystemClock());
    gh.lazySingleton<_i207.Talker>(
      () => registerModule.talker(gh<_i411.AppConfig>()),
    );
    gh.lazySingleton<_i858.LocationService>(
      () => _i265.GeolocatorLocationService(gh<_i699.GeolocatorPlatform>()),
    );
    gh.lazySingleton<_i963.PreferencesStore>(
      () => _i963.PreferencesStore(gh<_i460.SharedPreferencesWithCache>()),
    );
    gh.lazySingleton<_i866.NetworkInfo>(
      () => _i160.ConnectivityNetworkInfo(gh<_i895.Connectivity>()),
    );
    gh.lazySingleton<_i655.OnboardingLocalDataSource>(
      () => _i655.OnboardingLocalDataSource(gh<_i963.PreferencesStore>()),
    );
    gh.lazySingleton<_i547.LocationRepository>(
      () => _i242.LocationRepositoryImpl(gh<_i858.LocationService>()),
    );
    gh.lazySingleton<_i326.AppLogger>(
      () => _i326.AppLogger(gh<_i207.Talker>()),
    );
    gh.lazySingleton<_i173.FavoritesRepository>(
      () => _i784.FavoritesRepositoryImpl(
        gh<_i952.FavoritesLocalDataSource>(),
        gh<_i178.Clock>(),
        gh<_i326.AppLogger>(),
      ),
    );
    gh.lazySingleton<_i221.SettingsLocalDataSource>(
      () => _i221.SettingsLocalDataSource(
        gh<_i963.PreferencesStore>(),
        gh<_i326.AppLogger>(),
      ),
    );
    gh.factory<_i989.WatchConnectivity>(
      () => _i989.WatchConnectivity(gh<_i866.NetworkInfo>()),
    );
    gh.lazySingleton<_i361.Dio>(
      () => registerModule.dio(gh<_i411.AppConfig>(), gh<_i326.AppLogger>()),
    );
    gh.lazySingleton<_i100.CrashReporter>(
      () => _i787.LogOnlyCrashReporter(gh<_i326.AppLogger>()),
    );
    gh.lazySingleton<_i318.OnboardingRepository>(
      () =>
          _i851.OnboardingRepositoryImpl(gh<_i655.OnboardingLocalDataSource>()),
    );
    gh.factory<_i531.GetCurrentPosition>(
      () => _i531.GetCurrentPosition(gh<_i547.LocationRepository>()),
    );
    gh.factory<_i456.OpenAppSettings>(
      () => _i456.OpenAppSettings(gh<_i547.LocationRepository>()),
    );
    gh.factory<_i711.OpenLocationSettings>(
      () => _i711.OpenLocationSettings(gh<_i547.LocationRepository>()),
    );
    gh.factory<_i1015.RequestLocationPermission>(
      () => _i1015.RequestLocationPermission(gh<_i547.LocationRepository>()),
    );
    gh.lazySingleton<_i596.SettingsRepository>(
      () => _i635.SettingsRepositoryImpl(
        gh<_i221.SettingsLocalDataSource>(),
        gh<_i326.AppLogger>(),
      ),
    );
    gh.factory<_i541.AddFavorite>(
      () => _i541.AddFavorite(gh<_i173.FavoritesRepository>()),
    );
    gh.factory<_i901.RemoveFavorite>(
      () => _i901.RemoveFavorite(gh<_i173.FavoritesRepository>()),
    );
    gh.factory<_i740.ReorderFavorites>(
      () => _i740.ReorderFavorites(gh<_i173.FavoritesRepository>()),
    );
    gh.factory<_i905.RestoreFavorite>(
      () => _i905.RestoreFavorite(gh<_i173.FavoritesRepository>()),
    );
    gh.factory<_i233.WatchFavoritesCount>(
      () => _i233.WatchFavoritesCount(gh<_i173.FavoritesRepository>()),
    );
    gh.factory<_i549.WatchFavorites>(
      () => _i549.WatchFavorites(gh<_i173.FavoritesRepository>()),
    );
    gh.factory<_i695.WatchIsFavorite>(
      () => _i695.WatchIsFavorite(gh<_i173.FavoritesRepository>()),
    );
    gh.lazySingleton<_i294.AppBlocObserver>(
      () =>
          _i294.AppBlocObserver(gh<_i207.Talker>(), gh<_i100.CrashReporter>()),
    );
    gh.lazySingleton<_i459.RecentSearchesRepository>(
      () => _i412.RecentSearchesRepositoryImpl(
        gh<_i888.RecentSearchesLocalDataSource>(),
        gh<_i178.Clock>(),
        gh<_i326.AppLogger>(),
      ),
    );
    gh.factoryParam<_i880.FavoriteToggleCubit, _i1059.City, dynamic>(
      (_city, _) => _i880.FavoriteToggleCubit(
        gh<_i695.WatchIsFavorite>(),
        gh<_i233.WatchFavoritesCount>(),
        gh<_i541.AddFavorite>(),
        gh<_i901.RemoveFavorite>(),
        _city,
      ),
    );
    gh.factory<_i658.GetHomeCity>(
      () => _i658.GetHomeCity(gh<_i596.SettingsRepository>()),
    );
    gh.factory<_i697.GetSettings>(
      () => _i697.GetSettings(gh<_i596.SettingsRepository>()),
    );
    gh.factory<_i778.SetHomeCity>(
      () => _i778.SetHomeCity(gh<_i596.SettingsRepository>()),
    );
    gh.factory<_i101.UpdateLocale>(
      () => _i101.UpdateLocale(gh<_i596.SettingsRepository>()),
    );
    gh.factory<_i1040.UpdateThemeMode>(
      () => _i1040.UpdateThemeMode(gh<_i596.SettingsRepository>()),
    );
    gh.factory<_i491.UpdateUnits>(
      () => _i491.UpdateUnits(gh<_i596.SettingsRepository>()),
    );
    gh.lazySingleton<_i542.GeocodingApi>(
      () => _i542.GeocodingApi(gh<_i361.Dio>()),
    );
    gh.lazySingleton<_i672.WeatherApi>(() => _i672.WeatherApi(gh<_i361.Dio>()));
    gh.factoryParam<_i478.AppSettingsCubit, _i845.AppSettings, dynamic>(
      (initialState, _) => _i478.AppSettingsCubit(
        initialState,
        gh<_i491.UpdateUnits>(),
        gh<_i1040.UpdateThemeMode>(),
        gh<_i101.UpdateLocale>(),
      ),
    );
    gh.factory<_i420.ConnectivityCubit>(
      () => _i420.ConnectivityCubit(gh<_i989.WatchConnectivity>()),
    );
    gh.factory<_i119.CompleteOnboarding>(
      () => _i119.CompleteOnboarding(gh<_i318.OnboardingRepository>()),
    );
    gh.factory<_i192.GetOnboardingStatus>(
      () => _i192.GetOnboardingStatus(gh<_i318.OnboardingRepository>()),
    );
    gh.lazySingleton<_i646.GeocodingRemoteDataSource>(
      () => _i646.GeocodingRemoteDataSource(gh<_i542.GeocodingApi>()),
    );
    gh.factory<_i424.OnboardingCubit>(
      () => _i424.OnboardingCubit(
        gh<_i1015.RequestLocationPermission>(),
        gh<_i119.CompleteOnboarding>(),
        gh<_i778.SetHomeCity>(),
        gh<_i456.OpenAppSettings>(),
        gh<_i711.OpenLocationSettings>(),
      ),
    );
    gh.factory<_i725.ClearRecentSearches>(
      () => _i725.ClearRecentSearches(gh<_i459.RecentSearchesRepository>()),
    );
    gh.factory<_i1021.GetRecentSearches>(
      () => _i1021.GetRecentSearches(gh<_i459.RecentSearchesRepository>()),
    );
    gh.factory<_i876.SaveRecentSearch>(
      () => _i876.SaveRecentSearch(gh<_i459.RecentSearchesRepository>()),
    );
    gh.factory<_i41.ResolveWeatherLocation>(
      () => _i41.ResolveWeatherLocation(
        gh<_i531.GetCurrentPosition>(),
        gh<_i658.GetHomeCity>(),
      ),
    );
    gh.lazySingleton<_i355.WeatherRemoteDataSource>(
      () => _i355.WeatherRemoteDataSource(gh<_i672.WeatherApi>()),
    );
    gh.lazySingleton<_i1006.GeocodingRepository>(
      () =>
          _i132.GeocodingRepositoryImpl(gh<_i646.GeocodingRemoteDataSource>()),
    );
    gh.lazySingleton<_i865.OnboardingGuard>(
      () => _i865.OnboardingGuard(
        gh<_i192.GetOnboardingStatus>(),
        gh<_i326.AppLogger>(),
      ),
    );
    gh.factory<_i92.GetCityFromCoordinates>(
      () => _i92.GetCityFromCoordinates(gh<_i1006.GeocodingRepository>()),
    );
    gh.factory<_i68.SearchCities>(
      () => _i68.SearchCities(gh<_i1006.GeocodingRepository>()),
    );
    gh.lazySingleton<_i647.AppRouter>(
      () => _i647.AppRouter(gh<_i865.OnboardingGuard>()),
    );
    gh.lazySingleton<_i504.WeatherRepository>(
      () => _i530.WeatherRepositoryImpl(
        gh<_i355.WeatherRemoteDataSource>(),
        gh<_i113.WeatherLocalDataSource>(),
        gh<_i178.Clock>(),
        gh<_i326.AppLogger>(),
      ),
    );
    gh.factory<_i641.FetchWeather>(
      () => _i641.FetchWeather(
        gh<_i504.WeatherRepository>(),
        gh<_i9.AggregateDailyForecast>(),
        gh<_i178.Clock>(),
      ),
    );
    gh.factory<_i91.GetCachedWeather>(
      () => _i91.GetCachedWeather(
        gh<_i504.WeatherRepository>(),
        gh<_i9.AggregateDailyForecast>(),
        gh<_i178.Clock>(),
      ),
    );
    gh.factory<_i475.SearchBloc>(
      () => _i475.SearchBloc(
        gh<_i68.SearchCities>(),
        gh<_i1021.GetRecentSearches>(),
        gh<_i876.SaveRecentSearch>(),
        gh<_i725.ClearRecentSearches>(),
      ),
    );
    gh.factory<_i387.RefreshFavoritesWeather>(
      () => _i387.RefreshFavoritesWeather(gh<_i641.FetchWeather>()),
    );
    gh.factory<_i745.ClearWeatherCache>(
      () => _i745.ClearWeatherCache(gh<_i504.WeatherRepository>()),
    );
    gh.factoryParam<_i950.WeatherBloc, _i203.WeatherTarget, dynamic>(
      (_target, _) => _i950.WeatherBloc(
        gh<_i41.ResolveWeatherLocation>(),
        gh<_i91.GetCachedWeather>(),
        gh<_i92.GetCityFromCoordinates>(),
        gh<_i641.FetchWeather>(),
        gh<_i1015.RequestLocationPermission>(),
        gh<_i778.SetHomeCity>(),
        gh<_i456.OpenAppSettings>(),
        gh<_i711.OpenLocationSettings>(),
        gh<_i178.Clock>(),
        _target,
      ),
    );
    gh.factory<_i7.FavoritesCubit>(
      () => _i7.FavoritesCubit(
        gh<_i549.WatchFavorites>(),
        gh<_i91.GetCachedWeather>(),
        gh<_i387.RefreshFavoritesWeather>(),
        gh<_i901.RemoveFavorite>(),
        gh<_i905.RestoreFavorite>(),
        gh<_i740.ReorderFavorites>(),
        gh<_i178.Clock>(),
      ),
    );
    gh.factory<_i97.SettingsCubit>(
      () => _i97.SettingsCubit(
        gh<_i658.GetHomeCity>(),
        gh<_i778.SetHomeCity>(),
        gh<_i745.ClearWeatherCache>(),
      ),
    );
    return this;
  }
}

class _$RegisterModule extends _i731.RegisterModule {}
