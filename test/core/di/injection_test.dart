import 'dart:io';

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:geolocator/geolocator.dart';
import 'package:injectable/injectable.dart' show Environment;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';
import 'package:talker_flutter/talker_flutter.dart';
import 'package:weather_app/app/router/app_router.dart';
import 'package:weather_app/app/router/guards/onboarding_guard.dart';
import 'package:weather_app/core/config/app_config.dart';
import 'package:weather_app/core/config/flavor.dart';
import 'package:weather_app/core/di/injection.dart';
import 'package:weather_app/core/error/result.dart';
import 'package:weather_app/core/location/geolocator_location_service.dart';
import 'package:weather_app/core/location/location_service.dart';
import 'package:weather_app/core/monitoring/app_bloc_observer.dart';
import 'package:weather_app/core/monitoring/app_logger.dart';
import 'package:weather_app/core/monitoring/crash_reporter.dart';
import 'package:weather_app/core/monitoring/log_only_crash_reporter.dart';
import 'package:weather_app/core/network/connectivity_network_info.dart';
import 'package:weather_app/core/network/interceptors/api_key_interceptor.dart';
import 'package:weather_app/core/network/network_info.dart';
import 'package:weather_app/core/storage/database/app_database.dart';
import 'package:weather_app/core/storage/preferences/preference_key.dart';
import 'package:weather_app/core/storage/preferences/preferences_store.dart';
import 'package:weather_app/core/utils/clock.dart';
import 'package:weather_app/core/utils/system_clock.dart';
import 'package:weather_app/core/utils/units.dart';
import 'package:weather_app/features/connectivity/domain/usecases/watch_connectivity_use_case.dart';
import 'package:weather_app/features/connectivity/presentation/cubit/connectivity_cubit.dart';
import 'package:weather_app/features/connectivity/presentation/cubit/connectivity_state.dart';
import 'package:weather_app/features/favorites/data/datasources/favorites_local_data_source.dart';
import 'package:weather_app/features/favorites/data/repositories/favorites_repository_impl.dart';
import 'package:weather_app/features/favorites/domain/entities/add_favorite_outcome.dart';
import 'package:weather_app/features/favorites/domain/repositories/favorites_repository.dart';
import 'package:weather_app/features/favorites/domain/usecases/add_favorite_use_case.dart';
import 'package:weather_app/features/favorites/domain/usecases/refresh_favorites_weather_use_case.dart';
import 'package:weather_app/features/favorites/domain/usecases/remove_favorite_use_case.dart';
import 'package:weather_app/features/favorites/domain/usecases/reorder_favorites_use_case.dart';
import 'package:weather_app/features/favorites/domain/usecases/restore_favorite_use_case.dart';
import 'package:weather_app/features/favorites/domain/usecases/watch_favorites_count_use_case.dart';
import 'package:weather_app/features/favorites/domain/usecases/watch_favorites_use_case.dart';
import 'package:weather_app/features/favorites/domain/usecases/watch_is_favorite_use_case.dart';
import 'package:weather_app/features/favorites/presentation/cubit/favorites_cubit.dart';
import 'package:weather_app/features/favorites/presentation/cubit/favorites_state.dart';
import 'package:weather_app/features/location/data/datasources/geocoding_api.dart';
import 'package:weather_app/features/location/data/datasources/geocoding_remote_data_source.dart';
import 'package:weather_app/features/location/data/repositories/geocoding_repository_impl.dart';
import 'package:weather_app/features/location/data/repositories/location_repository_impl.dart';
import 'package:weather_app/features/location/domain/entities/city.dart';
import 'package:weather_app/features/location/domain/repositories/geocoding_repository.dart';
import 'package:weather_app/features/location/domain/repositories/location_repository.dart';
import 'package:weather_app/features/location/domain/usecases/get_city_from_coordinates_use_case.dart';
import 'package:weather_app/features/location/domain/usecases/get_current_position_use_case.dart';
import 'package:weather_app/features/location/domain/usecases/open_app_settings_use_case.dart';
import 'package:weather_app/features/location/domain/usecases/open_location_settings_use_case.dart';
import 'package:weather_app/features/location/domain/usecases/request_location_permission_use_case.dart';
import 'package:weather_app/features/onboarding/data/repositories/onboarding_repository_impl.dart';
import 'package:weather_app/features/onboarding/domain/repositories/onboarding_repository.dart';
import 'package:weather_app/features/onboarding/domain/usecases/complete_onboarding_use_case.dart';
import 'package:weather_app/features/onboarding/domain/usecases/get_onboarding_status_use_case.dart';
import 'package:weather_app/features/onboarding/presentation/cubit/onboarding_cubit.dart';
import 'package:weather_app/features/onboarding/presentation/cubit/onboarding_state.dart';
import 'package:weather_app/features/search/data/datasources/recent_searches_local_data_source.dart';
import 'package:weather_app/features/search/data/repositories/recent_searches_repository_impl.dart';
import 'package:weather_app/features/search/domain/repositories/recent_searches_repository.dart';
import 'package:weather_app/features/search/domain/usecases/clear_recent_searches_use_case.dart';
import 'package:weather_app/features/search/domain/usecases/get_recent_searches_use_case.dart';
import 'package:weather_app/features/search/domain/usecases/save_recent_search_use_case.dart';
import 'package:weather_app/features/search/domain/usecases/search_cities_use_case.dart';
import 'package:weather_app/features/settings/data/repositories/settings_repository_impl.dart';
import 'package:weather_app/features/settings/domain/entities/app_settings.dart';
import 'package:weather_app/features/settings/domain/entities/app_theme_mode.dart';
import 'package:weather_app/features/settings/domain/repositories/settings_repository.dart';
import 'package:weather_app/features/settings/domain/usecases/get_home_city_use_case.dart';
import 'package:weather_app/features/settings/domain/usecases/get_settings_use_case.dart';
import 'package:weather_app/features/settings/domain/usecases/set_home_city_use_case.dart';
import 'package:weather_app/features/settings/domain/usecases/update_locale_use_case.dart';
import 'package:weather_app/features/settings/domain/usecases/update_theme_mode_use_case.dart';
import 'package:weather_app/features/settings/domain/usecases/update_units_use_case.dart';
import 'package:weather_app/features/settings/presentation/cubit/app_settings_cubit.dart';
import 'package:weather_app/features/settings/presentation/cubit/settings_cubit.dart';
import 'package:weather_app/features/settings/presentation/cubit/settings_state.dart';
import 'package:weather_app/features/weather/data/datasources/weather_api.dart';
import 'package:weather_app/features/weather/data/datasources/weather_local_data_source.dart';
import 'package:weather_app/features/weather/data/datasources/weather_remote_data_source.dart';
import 'package:weather_app/features/weather/data/repositories/weather_repository_impl.dart';
import 'package:weather_app/features/weather/domain/repositories/weather_repository.dart';
import 'package:weather_app/features/weather/domain/usecases/aggregate_daily_forecast_use_case.dart';
import 'package:weather_app/features/weather/domain/usecases/clear_weather_cache_use_case.dart';
import 'package:weather_app/features/weather/domain/usecases/fetch_weather_use_case.dart';
import 'package:weather_app/features/weather/domain/usecases/get_cached_weather_use_case.dart';
import 'package:weather_app/features/weather/domain/usecases/resolve_weather_location_use_case.dart';
import 'package:weather_app/features/weather/presentation/bloc/weather_bloc.dart';
import 'package:weather_app/features/weather/presentation/bloc/weather_state.dart';
import 'package:weather_app/features/weather/presentation/bloc/weather_target.dart';
import 'package:weather_app/features/weather/presentation/cubit/favorite_toggle_cubit.dart';
import 'package:weather_app/features/weather/presentation/cubit/favorite_toggle_state.dart';

import '../../helpers/fake_path_provider.dart';

void main() {
  AppConfig configFor(Flavor flavor) => AppConfig.create(
    flavor: flavor,
    openWeatherApiKey: 'test-key',
    openWeatherBaseUrl: 'https://api.example.com',
  );

  setUp(() {
    SharedPreferencesAsyncPlatform.instance =
        InMemorySharedPreferencesAsync.withData({'units': 'imperial'});
  });

  tearDown(getIt.reset);

  group('configureDependencies', () {
    test('registers the given AppConfig as a singleton', () async {
      final config = configFor(Flavor.dev);

      await configureDependencies(config);

      expect(getIt<AppConfig>(), same(config));
      expect(getIt<AppConfig>(), same(getIt<AppConfig>()));
    });

    test('works for the prod flavor too', () async {
      final config = configFor(Flavor.prod);

      await configureDependencies(config);

      expect(getIt<AppConfig>().flavor, Flavor.prod);
    });

    test(
      'throws when called twice without a reset, so double setup is loud',
      () async {
        await configureDependencies(configFor(Flavor.dev));

        expect(
          () => configureDependencies(configFor(Flavor.dev)),
          throwsA(anything),
        );
      },
    );
  });

  group('RegisterModule and annotated classes', () {
    test('share one Talker between AppLogger and the container', () async {
      await configureDependencies(configFor(Flavor.dev));

      expect(getIt<AppLogger>().talker, same(getIt<Talker>()));
      expect(getIt<AppLogger>(), same(getIt<AppLogger>()));
    });

    test('use the log-only crash reporter until Firebase exists', () async {
      await configureDependencies(configFor(Flavor.prod));

      expect(getIt<CrashReporter>(), isA<LogOnlyCrashReporter>());
      expect(getIt<CrashReporter>(), same(getIt<CrashReporter>()));
    });

    test('build one Dio on the configured base URL, with the API key '
        'interceptor', () async {
      await configureDependencies(configFor(Flavor.dev));

      final dio = getIt<Dio>();
      expect(dio, same(getIt<Dio>()));
      expect(dio.options.baseUrl, 'https://api.example.com');
      expect(dio.interceptors.whereType<ApiKeyInterceptor>(), hasLength(1));
    });

    test('provide the Bloc observer', () async {
      await configureDependencies(configFor(Flavor.dev));

      expect(getIt<AppBlocObserver>(), isA<AppBlocObserver>());
    });

    test("give the Talker the flavor's log level", () async {
      await configureDependencies(configFor(Flavor.prod));

      getIt<Talker>()
        ..info('dropped in prod')
        ..error('kept in prod');

      expect(getIt<Talker>().history.map((entry) => entry.message), [
        'kept in prod',
      ]);
    });
  });

  group('F9 connectivity dependencies', () {
    test('resolve WatchConnectivity', () async {
      await configureDependencies(configFor(Flavor.dev));

      expect(getIt<WatchConnectivity>(), isA<WatchConnectivity>());
    });

    test('build a new ConnectivityCubit each time, starting unknown', () async {
      await configureDependencies(configFor(Flavor.dev));

      final first = getIt<ConnectivityCubit>();
      final second = getIt<ConnectivityCubit>();

      expect(first, isNot(same(second)));
      expect(first.state, const ConnectivityState.unknown());
      await first.close();
      await second.close();
    });
  });

  group('storage and device services', () {
    test('load saved preferences before configureDependencies completes, so '
        'they can be read synchronously', () async {
      await configureDependencies(configFor(Flavor.dev));

      // A plain (not async) singleton by now: resolving it can't wait.
      expect(
        getIt<SharedPreferencesWithCache>(),
        same(getIt<SharedPreferencesWithCache>()),
      );
      expect(
        getIt<PreferencesStore>().getString(PreferenceKey.units),
        'imperial',
      );
      expect(getIt<PreferencesStore>(), same(getIt<PreferencesStore>()));
    });

    test('put NetworkInfo and LocationService on their plugins', () async {
      await configureDependencies(configFor(Flavor.prod));

      expect(getIt<NetworkInfo>(), isA<ConnectivityNetworkInfo>());
      expect(getIt<NetworkInfo>(), same(getIt<NetworkInfo>()));
      expect(getIt<LocationService>(), isA<GeolocatorLocationService>());
      expect(getIt<Connectivity>(), isA<Connectivity>());
      expect(getIt<GeolocatorPlatform>(), same(GeolocatorPlatform.instance));
    });

    group('AppDatabase', () {
      late Directory directory;

      setUp(() async {
        directory = await Directory.systemTemp.createTemp('injection_test');
        fakePathProvider(directory.path);
      });

      tearDown(() async {
        tearDownFakePathProvider();
        await directory.delete(recursive: true);
      });

      test(
        'is one lazy instance, closed when the container is reset',
        () async {
          await configureDependencies(configFor(Flavor.dev));
          final file = File('${directory.path}/${AppDatabase.fileName}.sqlite');

          expect(file.existsSync(), isFalse, reason: 'not opened at startup');

          final db = getIt<AppDatabase>();
          expect(db, same(getIt<AppDatabase>()));
          await db.customSelect('SELECT 1').get();
          expect(file.existsSync(), isTrue);

          await getIt.reset();

          await expectLater(
            db.customSelect('SELECT 1').get(),
            throwsA(anything),
            reason: 'closed by the dispose callback',
          );
        },
      );
    });
  });

  group('F1 start-up dependencies', () {
    test('resolve the settings and onboarding use cases on their '
        'repositories', () async {
      await configureDependencies(configFor(Flavor.dev));

      expect(getIt<GetSettings>(), isA<GetSettings>());
      expect(getIt<GetOnboardingStatus>(), isA<GetOnboardingStatus>());
      expect(getIt<SettingsRepository>(), isA<SettingsRepositoryImpl>());
      expect(getIt<OnboardingRepository>(), isA<OnboardingRepositoryImpl>());
    });

    test('build AppSettingsCubit from the settings passed in', () async {
      await configureDependencies(configFor(Flavor.dev));

      final cubit = getIt<AppSettingsCubit>(param1: AppSettings.defaults);
      addTearDown(cubit.close);

      expect(cubit.state, AppSettings.defaults);
    });

    test('share one OnboardingGuard and one AppRouter', () async {
      await configureDependencies(configFor(Flavor.dev));

      expect(getIt<OnboardingGuard>(), same(getIt<OnboardingGuard>()));
      expect(getIt<AppRouter>(), same(getIt<AppRouter>()));
    });

    test('pass saved preferences through to GetSettings', () async {
      SharedPreferencesAsyncPlatform.instance =
          InMemorySharedPreferencesAsync.withData({'themeMode': 'dark'});
      await configureDependencies(configFor(Flavor.dev));

      final result = await getIt<GetSettings>()();

      expect(
        result,
        Result<AppSettings>.success(
          AppSettings.defaults.copyWith(themeMode: AppThemeMode.dark),
        ),
      );
    });
  });

  group('environmentFor', () {
    test('maps each flavor to the injectable environment of the same name', () {
      expect(environmentFor(Flavor.dev), Environment.dev);
      expect(environmentFor(Flavor.prod), Environment.prod);
    });
  });

  group('F2 onboarding dependencies', () {
    test(
      'resolve the onboarding use cases and the location repository',
      () async {
        await configureDependencies(configFor(Flavor.dev));

        expect(
          getIt<RequestLocationPermission>(),
          isA<RequestLocationPermission>(),
        );
        expect(getIt<CompleteOnboarding>(), isA<CompleteOnboarding>());
        expect(getIt<SetHomeCity>(), isA<SetHomeCity>());
        expect(getIt<OpenAppSettings>(), isA<OpenAppSettings>());
        expect(getIt<OpenLocationSettings>(), isA<OpenLocationSettings>());
        expect(getIt<LocationRepository>(), isA<LocationRepositoryImpl>());
        expect(getIt<LocationRepository>(), same(getIt<LocationRepository>()));
      },
    );

    test('build a new OnboardingCubit each time, starting idle', () async {
      await configureDependencies(configFor(Flavor.dev));

      final first = getIt<OnboardingCubit>();
      final second = getIt<OnboardingCubit>();
      addTearDown(first.close);
      addTearDown(second.close);

      expect(first, isNot(same(second)));
      expect(first.state, const OnboardingState.idle());
    });

    test('save the home city through SetHomeCity', () async {
      await configureDependencies(configFor(Flavor.dev));

      final result = await getIt<SetHomeCity>()(
        const City(
          name: 'Pune',
          state: 'Maharashtra',
          country: 'IN',
          lat: 18.52,
          lon: 73.86,
        ),
      );

      expect(result, const Result<void>.success(null));
      expect(
        getIt<PreferencesStore>().getString(PreferenceKey.homeCity),
        '{"name":"Pune","country":"IN","lat":18.52,"lon":73.86,'
        '"state":"Maharashtra"}',
      );
    });

    test('mark onboarding complete through CompleteOnboarding', () async {
      await configureDependencies(configFor(Flavor.dev));

      expect(
        await getIt<CompleteOnboarding>()(),
        const Result<void>.success(null),
      );
      expect(
        await getIt<GetOnboardingStatus>()(),
        const Result<bool>.success(true),
      );
    });
  });

  group('F8 settings dependencies', () {
    late Directory directory;

    // ClearWeatherCache reaches AppDatabase, which opens a file in the app
    // documents directory.
    setUp(() async {
      directory = await Directory.systemTemp.createTemp('injection_test');
      fakePathProvider(directory.path);
    });

    tearDown(() async {
      await getIt.reset();
      tearDownFakePathProvider();
      await directory.delete(recursive: true);
    });

    test('resolve the F8 use cases', () async {
      await configureDependencies(configFor(Flavor.dev));

      expect(getIt<UpdateUnits>(), isA<UpdateUnits>());
      expect(getIt<UpdateThemeMode>(), isA<UpdateThemeMode>());
      expect(getIt<UpdateLocale>(), isA<UpdateLocale>());
      expect(getIt<ClearWeatherCache>(), isA<ClearWeatherCache>());
    });

    test('build a new SettingsCubit each time, starting empty', () async {
      await configureDependencies(configFor(Flavor.dev));

      final first = getIt<SettingsCubit>();
      final second = getIt<SettingsCubit>();
      addTearDown(first.close);
      addTearDown(second.close);

      expect(first, isNot(same(second)));
      expect(first.state, const SettingsState());
    });

    test('save units to preferences through UpdateUnits', () async {
      SharedPreferencesAsyncPlatform.instance =
          InMemorySharedPreferencesAsync.empty();
      await configureDependencies(configFor(Flavor.dev));

      final saved = await getIt<UpdateUnits>()(Units.imperial);
      final read = await getIt<GetSettings>()();

      expect(saved, const Result<void>.success(null));
      expect(
        read,
        Result<AppSettings>.success(
          AppSettings.defaults.copyWith(units: Units.imperial),
        ),
      );
    });
  });

  group('F3 weather dependencies', () {
    const pune = City(
      name: 'Pune',
      state: 'Maharashtra',
      country: 'IN',
      lat: 18.52,
      lon: 73.86,
    );
    late Directory directory;

    // The weather data sources use AppDatabase, which opens a file in the
    // app documents directory.
    setUp(() async {
      directory = await Directory.systemTemp.createTemp('injection_test');
      fakePathProvider(directory.path);
    });

    // Reset before the directory goes, so the database closes first.
    tearDown(() async {
      await getIt.reset();
      tearDownFakePathProvider();
      await directory.delete(recursive: true);
    });

    test('resolve the weather and location use cases', () async {
      await configureDependencies(configFor(Flavor.dev));

      expect(getIt<AggregateDailyForecast>(), isA<AggregateDailyForecast>());
      expect(getIt<GetCachedWeather>(), isA<GetCachedWeather>());
      expect(getIt<FetchWeather>(), isA<FetchWeather>());
      expect(getIt<ResolveWeatherLocation>(), isA<ResolveWeatherLocation>());
      expect(getIt<GetCurrentPosition>(), isA<GetCurrentPosition>());
      expect(getIt<GetCityFromCoordinates>(), isA<GetCityFromCoordinates>());
      expect(getIt<GetHomeCity>(), isA<GetHomeCity>());
    });

    test('bind the repositories and data sources as singletons', () async {
      await configureDependencies(configFor(Flavor.dev));

      expect(getIt<WeatherRepository>(), isA<WeatherRepositoryImpl>());
      expect(getIt<GeocodingRepository>(), isA<GeocodingRepositoryImpl>());
      expect(getIt<WeatherRepository>(), same(getIt<WeatherRepository>()));
      expect(getIt<GeocodingRepository>(), same(getIt<GeocodingRepository>()));
      expect(
        getIt<WeatherRemoteDataSource>(),
        same(getIt<WeatherRemoteDataSource>()),
      );
      expect(
        getIt<WeatherLocalDataSource>(),
        same(getIt<WeatherLocalDataSource>()),
      );
      expect(
        getIt<GeocodingRemoteDataSource>(),
        same(getIt<GeocodingRemoteDataSource>()),
      );
      expect(getIt<WeatherApi>(), same(getIt<WeatherApi>()));
      expect(getIt<GeocodingApi>(), same(getIt<GeocodingApi>()));
    });

    test('use the system clock', () async {
      await configureDependencies(configFor(Flavor.dev));

      expect(getIt<Clock>(), isA<SystemClock>());
    });

    test('build a new WeatherBloc each time, starting initial', () async {
      await configureDependencies(configFor(Flavor.dev));

      final first = getIt<WeatherBloc>(
        param1: const WeatherTarget.currentLocation(),
      );
      final second = getIt<WeatherBloc>(
        param1: const WeatherTarget.currentLocation(),
      );
      addTearDown(first.close);
      addTearDown(second.close);

      expect(first, isNot(same(second)));
      expect(first.state, const WeatherState.initial());
    });

    test('build a WeatherBloc for a city target', () async {
      await configureDependencies(configFor(Flavor.dev));

      final bloc = getIt<WeatherBloc>(param1: const WeatherTarget.city(pune));
      addTearDown(bloc.close);

      expect(bloc.state, const WeatherState.initial());
    });

    test('read the saved home city through GetHomeCity', () async {
      await configureDependencies(configFor(Flavor.dev));

      await getIt<SetHomeCity>()(pune);

      expect(await getIt<GetHomeCity>()(), const Result<City?>.success(pune));
    });
  });

  group('F4 and F7 favourites dependencies', () {
    const pune = City(
      name: 'Pune',
      state: 'Maharashtra',
      country: 'IN',
      lat: 18.52,
      lon: 73.86,
    );
    late Directory directory;

    // The favourites data source uses AppDatabase, which opens a file in the
    // app documents directory.
    setUp(() async {
      directory = await Directory.systemTemp.createTemp('injection_test');
      fakePathProvider(directory.path);
    });

    // Reset before the directory goes, so the database closes first.
    tearDown(() async {
      await getIt.reset();
      tearDownFakePathProvider();
      await directory.delete(recursive: true);
    });

    test('resolve the four favourites use cases', () async {
      await configureDependencies(configFor(Flavor.dev));

      expect(getIt<WatchIsFavorite>(), isA<WatchIsFavorite>());
      expect(getIt<WatchFavoritesCount>(), isA<WatchFavoritesCount>());
      expect(getIt<AddFavorite>(), isA<AddFavorite>());
      expect(getIt<RemoveFavorite>(), isA<RemoveFavorite>());
    });

    test('resolve the F7 favourites use cases', () async {
      await configureDependencies(configFor(Flavor.dev));

      expect(getIt<WatchFavorites>(), isA<WatchFavorites>());
      expect(getIt<ReorderFavorites>(), isA<ReorderFavorites>());
      expect(getIt<RestoreFavorite>(), isA<RestoreFavorite>());
      expect(getIt<RefreshFavoritesWeather>(), isA<RefreshFavoritesWeather>());
    });

    test('build a new FavoritesCubit each time, starting loading', () async {
      await configureDependencies(configFor(Flavor.dev));

      final first = getIt<FavoritesCubit>();
      final second = getIt<FavoritesCubit>();
      addTearDown(first.close);
      addTearDown(second.close);

      expect(first, isNot(same(second)));
      expect(first.state, const FavoritesState.loading());
    });

    test('bind FavoritesRepository and FavoritesLocalDataSource as '
        'singletons', () async {
      await configureDependencies(configFor(Flavor.dev));

      expect(getIt<FavoritesRepository>(), isA<FavoritesRepositoryImpl>());
      expect(getIt<FavoritesRepository>(), same(getIt<FavoritesRepository>()));
      expect(
        getIt<FavoritesLocalDataSource>(),
        same(getIt<FavoritesLocalDataSource>()),
      );
    });

    test(
      'build a new FavoriteToggleCubit for a city, starting loading',
      () async {
        await configureDependencies(configFor(Flavor.dev));

        final first = getIt<FavoriteToggleCubit>(param1: pune);
        final second = getIt<FavoriteToggleCubit>(param1: pune);
        addTearDown(first.close);
        addTearDown(second.close);

        expect(first, isNot(same(second)));
        expect(first.state, const FavoriteToggleState.loading());
      },
    );

    test('resolve the search use cases', () async {
      await configureDependencies(configFor(Flavor.dev));

      expect(getIt<SearchCities>(), isA<SearchCities>());
      expect(getIt<GetRecentSearches>(), isA<GetRecentSearches>());
      expect(getIt<SaveRecentSearch>(), isA<SaveRecentSearch>());
      expect(getIt<ClearRecentSearches>(), isA<ClearRecentSearches>());
    });

    test('bind RecentSearchesRepository and RecentSearchesLocalDataSource as '
        'singletons', () async {
      await configureDependencies(configFor(Flavor.dev));

      expect(
        getIt<RecentSearchesRepository>(),
        isA<RecentSearchesRepositoryImpl>(),
      );
      expect(
        getIt<RecentSearchesRepository>(),
        same(getIt<RecentSearchesRepository>()),
      );
      expect(
        getIt<RecentSearchesLocalDataSource>(),
        same(getIt<RecentSearchesLocalDataSource>()),
      );
    });

    test('save and watch a favourite through the real database', () async {
      await configureDependencies(configFor(Flavor.dev));

      expect(
        await getIt<AddFavorite>()(pune),
        const Result<AddFavoriteOutcome>.success(AddFavoriteOutcome.added),
      );
      expect(await getIt<WatchIsFavorite>()(pune).first, isTrue);

      await getIt<RemoveFavorite>()(pune);
      expect(await getIt<WatchIsFavorite>()(pune).first, isFalse);
    });
  });
}
