import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:weather_app/core/error/failures.dart';
import 'package:weather_app/core/error/result.dart';
import 'package:weather_app/core/location/coordinates.dart';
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
import 'package:weather_app/features/weather/presentation/bloc/weather_bloc.dart';
import 'package:weather_app/features/weather/presentation/bloc/weather_event.dart';
import 'package:weather_app/features/weather/presentation/bloc/weather_state.dart';
import 'package:weather_app/features/weather/presentation/bloc/weather_target.dart';

import '../../../../helpers/fake_clock.dart';
import '../../../../helpers/weather_fixtures.dart';

class _MockResolve extends Mock implements ResolveWeatherLocation;

class _MockCached extends Mock implements GetCachedWeather;

class _MockGeocode extends Mock implements GetCityFromCoordinates;

class _MockFetch extends Mock implements FetchWeather;

class _MockRequest extends Mock implements RequestLocationPermission;

class _MockSetHome extends Mock implements SetHomeCity;

class _MockAppSettings extends Mock implements OpenAppSettings;

class _MockLocationSettings extends Mock implements OpenLocationSettings;

void main() {
  final now = DateTime.utc(2026, 12, 3, 6);
  const device = Coordinates(lat: 18.5, lon: 73.8);
  const geocoded = City(name: 'Pune', country: 'IN', lat: 18.52, lon: 73.86);
  final fresh = bundle().copyWith(fetchedAt: now);
  final cachedBundle = bundle().copyWith(
    fetchedAt: now.subtract(const Duration(minutes: 30)),
    isStale: true,
  );

  late _MockResolve resolve;
  late _MockCached cached;
  late _MockGeocode geocode;
  late _MockFetch fetch;
  late _MockRequest request;
  late _MockSetHome setHome;
  late _MockAppSettings appSettings;
  late _MockLocationSettings locationSettings;
  late FakeClock clock;

  setUpAll(() {
    registerFallbackValue(device);
    registerFallbackValue(pune);
  });

  setUp(() {
    resolve = _MockResolve();
    cached = _MockCached();
    geocode = _MockGeocode();
    fetch = _MockFetch();
    request = _MockRequest();
    setHome = _MockSetHome();
    appSettings = _MockAppSettings();
    locationSettings = _MockLocationSettings();
    clock = FakeClock(now);
    when(() => cached(any()))
        .thenAnswer((_) async => const Result.success(null));
    when(() => fetch(any())).thenAnswer((_) async => Result.success(fresh));
    when(() => setHome(any()))
        .thenAnswer((_) async => const Result.success(null));
    when(appSettings.call).thenAnswer((_) async => const Result.success(true));
    when(locationSettings.call)
        .thenAnswer((_) async => const Result.success(true));
  });

  WeatherBloc build() => WeatherBloc(
    resolve,
    cached,
    geocode,
    fetch,
    request,
    setHome,
    appSettings,
    locationSettings,
    clock,
    const WeatherTarget.currentLocation(),
  );

  WeatherBloc buildCity([City city = pune]) => WeatherBloc(
    resolve,
    cached,
    geocode,
    fetch,
    request,
    setHome,
    appSettings,
    locationSettings,
    clock,
    WeatherTarget.city(city),
  );

  void source(LocationSource s) =>
      when(resolve.call).thenAnswer((_) async => s);

  void cache(WeatherBundle? b) =>
      when(() => cached(any())).thenAnswer((_) async => Result.success(b));

  WeatherState loaded(
    WeatherBundle b, {
    bool refreshing = false,
    Failure? failure,
  }) => WeatherState.loaded(
    bundle: b,
    now: now,
    isRefreshing: refreshing,
    refreshFailure: failure,
  );

  const home = LocationSource.homeCity(pune);
  const gps = LocationSource.device(device);

  group('requested', () {
    blocTest<WeatherBloc, WeatherState>(
      'emits [loading, noLocation] when there is no location source',
      setUp: () => source(const LocationSource.none()),
      build: build,
      act: (b) => b.add(const WeatherEvent.requested()),
      expect: () => [
        const WeatherState.loading(),
        const WeatherState.noLocation(),
      ],
    );

    blocTest<WeatherBloc, WeatherState>(
      'emits [loading, loaded(fresh)] for the home city with no cache',
      setUp: () => source(home),
      build: build,
      act: (b) => b.add(const WeatherEvent.requested()),
      expect: () => [const WeatherState.loading(), loaded(fresh)],
    );

    blocTest<WeatherBloc, WeatherState>(
      'emits [loading, loaded(cached, refreshing), loaded(fresh)] when a '
      'cache exists and the fetch succeeds',
      setUp: () {
        source(home);
        cache(cachedBundle);
      },
      build: build,
      act: (b) => b.add(const WeatherEvent.requested()),
      expect: () => [
        const WeatherState.loading(),
        loaded(cachedBundle, refreshing: true),
        loaded(fresh),
      ],
    );

    blocTest<WeatherBloc, WeatherState>(
      'keeps the cached bundle with refreshFailure when the fetch fails '
      'after a cache hit',
      setUp: () {
        source(home);
        cache(cachedBundle);
        when(() => fetch(any()))
            .thenAnswer((_) async => const Result.err(Failure.network()));
      },
      build: build,
      act: (b) => b.add(const WeatherEvent.requested()),
      expect: () => [
        const WeatherState.loading(),
        loaded(cachedBundle, refreshing: true),
        loaded(cachedBundle, failure: const Failure.network()),
      ],
    );

    blocTest<WeatherBloc, WeatherState>(
      'emits [loading, error] when the fetch fails with no cache',
      setUp: () {
        source(home);
        when(() => fetch(any())).thenAnswer(
          (_) async => const Result.err(Failure.server(statusCode: 500)),
        );
      },
      build: build,
      act: (b) => b.add(const WeatherEvent.requested()),
      expect: () => [
        const WeatherState.loading(),
        const WeatherState.error(Failure.server(statusCode: 500)),
      ],
    );

    blocTest<WeatherBloc, WeatherState>(
      'treats a CacheFailure as a miss',
      setUp: () {
        source(home);
        when(() => cached(any()))
            .thenAnswer((_) async => const Result.err(Failure.cache()));
      },
      build: build,
      act: (b) => b.add(const WeatherEvent.requested()),
      expect: () => [const WeatherState.loading(), loaded(fresh)],
    );

    blocTest<WeatherBloc, WeatherState>(
      'reuses the cached city name and skips reverse geocoding for a device '
      'location',
      setUp: () {
        source(gps);
        cache(cachedBundle);
      },
      build: build,
      act: (b) => b.add(const WeatherEvent.requested()),
      verify: (_) {
        verifyNever(() => geocode(any()));
        final target =
            verify(() => fetch(captureAny())).captured.single as City;
        expect(target.name, pune.name);
        expect(target.lat, device.lat);
        expect(target.lon, device.lon);
      },
    );

    blocTest<WeatherBloc, WeatherState>(
      'geocodes the device position when there is no cache',
      setUp: () {
        source(gps);
        when(() => geocode(any()))
            .thenAnswer((_) async => const Result.success(geocoded));
      },
      build: build,
      act: (b) => b.add(const WeatherEvent.requested()),
      expect: () => [const WeatherState.loading(), loaded(fresh)],
      verify: (_) {
        final target =
            verify(() => fetch(captureAny())).captured.single as City;
        expect(target.name, 'Pune');
        expect(target.lat, device.lat);
      },
    );

    blocTest<WeatherBloc, WeatherState>(
      'emits [loading, error(NotFoundFailure)] and does not fetch when '
      'geocoding finds nothing',
      setUp: () {
        source(gps);
        when(() => geocode(any()))
            .thenAnswer((_) async => const Result.err(Failure.notFound()));
      },
      build: build,
      act: (b) => b.add(const WeatherEvent.requested()),
      expect: () => [
        const WeatherState.loading(),
        const WeatherState.error(Failure.notFound()),
      ],
      verify: (_) => verifyNever(() => fetch(any())),
    );

    blocTest<WeatherBloc, WeatherState>(
      'restarts the load when requested again',
      setUp: () {
        source(home);
        final first = Completer<Result<WeatherBundle>>();
        var calls = 0;
        when(() => fetch(any())).thenAnswer((_) {
          calls++;
          return calls == 1
              ? first.future
              : Future.value(Result.success(fresh));
        });
        addTearDown(() => first.complete(Result.success(cachedBundle)));
      },
      build: build,
      act: (b) async {
        b.add(const WeatherEvent.requested());
        await Future<void>.delayed(Duration.zero);
        b.add(const WeatherEvent.requested());
      },
      // Equal consecutive states are dropped, so loading shows once; the
      // first load's result is never emitted.
      expect: () => [const WeatherState.loading(), loaded(fresh)],
    );
  });

  group('refreshed', () {
    final seed = loaded(fresh);

    blocTest<WeatherBloc, WeatherState>(
      'emits [loaded(refreshing), loaded(fresh)] on a successful refresh',
      setUp: () => source(home),
      build: build,
      seed: () => seed,
      act: (b) => b.add(const WeatherEvent.refreshed()),
      expect: () => [loaded(fresh, refreshing: true), loaded(fresh)],
    );

    blocTest<WeatherBloc, WeatherState>(
      'keeps the content restamped with refreshFailure when a refresh fails '
      'offline',
      setUp: () {
        source(home);
        clock.time = now.add(const Duration(minutes: 11));
        when(() => fetch(any()))
            .thenAnswer((_) async => const Result.err(Failure.network()));
      },
      build: build,
      seed: () => seed,
      act: (b) => b.add(const WeatherEvent.refreshed()),
      verify: (b) {
        final last = b.state as WeatherLoaded;
        expect(last.bundle.isStale, isTrue);
        expect(last.refreshFailure, const Failure.network());
        expect(last.isRefreshing, isFalse);
      },
    );

    blocTest<WeatherBloc, WeatherState>(
      'emits noLocation when the source is gone on refresh',
      setUp: () => source(const LocationSource.none()),
      build: build,
      seed: () => seed,
      act: (b) => b.add(const WeatherEvent.refreshed()),
      expect: () => [
        loaded(fresh, refreshing: true),
        const WeatherState.noLocation(),
      ],
    );

    blocTest<WeatherBloc, WeatherState>(
      'keeps the content when geocoding fails on refresh',
      setUp: () {
        source(gps);
        when(() => geocode(any()))
            .thenAnswer((_) async => const Result.err(Failure.network()));
      },
      build: build,
      seed: () => seed,
      act: (b) => b.add(const WeatherEvent.refreshed()),
      expect: () => [
        loaded(fresh, refreshing: true),
        loaded(fresh, failure: const Failure.network()),
      ],
    );

    blocTest<WeatherBloc, WeatherState>(
      'drops a second refresh while one is running',
      setUp: () {
        source(home);
        final gate = Completer<Result<WeatherBundle>>();
        when(() => fetch(any())).thenAnswer((_) => gate.future);
        addTearDown(() => gate.complete(Result.success(fresh)));
      },
      build: build,
      seed: () => seed,
      act: (b) async {
        b
          ..add(const WeatherEvent.refreshed())
          ..add(const WeatherEvent.refreshed());
        await Future<void>.delayed(Duration.zero);
      },
      verify: (_) => verify(() => fetch(any())).called(1),
    );

    for (final (label, state) in [
      ('initial', const WeatherState.initial()),
      ('loading', const WeatherState.loading()),
      ('noLocation', const WeatherState.noLocation()),
      ('error', const WeatherState.error(Failure.unknown())),
    ]) {
      blocTest<WeatherBloc, WeatherState>(
        'does nothing on refresh from $label',
        build: build,
        seed: () => state,
        act: (b) => b.add(const WeatherEvent.refreshed()),
        expect: () => <WeatherState>[],
      );
    }
  });

  group('locationAccessRequested', () {
    const seed = WeatherState.noLocation();

    blocTest<WeatherBloc, WeatherState>(
      'loads after access is granted',
      setUp: () {
        when(request.call).thenAnswer((_) async => const Result.success(null));
        source(home);
      },
      build: build,
      seed: () => seed,
      act: (b) => b.add(const WeatherEvent.locationAccessRequested()),
      expect: () => [
        const WeatherState.noLocation(isRequesting: true),
        const WeatherState.loading(),
        loaded(fresh),
      ],
    );

    blocTest<WeatherBloc, WeatherState>(
      'returns to noLocation when access is denied',
      setUp: () => when(request.call).thenAnswer(
        (_) async => const Result.err(Failure.locationPermissionDenied()),
      ),
      build: build,
      seed: () => seed,
      act: (b) => b.add(const WeatherEvent.locationAccessRequested()),
      expect: () => [
        const WeatherState.noLocation(isRequesting: true),
        const WeatherState.noLocation(),
      ],
    );

    for (final failure in const [
      Failure.locationPermanentlyDenied(),
      Failure.locationServiceDisabled(),
    ]) {
      blocTest<WeatherBloc, WeatherState>(
        'emits noLocation with blockedBy for $failure',
        setUp: () =>
            when(request.call).thenAnswer((_) async => Result.err(failure)),
        build: build,
        seed: () => seed,
        act: (b) => b.add(const WeatherEvent.locationAccessRequested()),
        expect: () => [
          const WeatherState.noLocation(isRequesting: true),
          WeatherState.noLocation(blockedBy: failure),
        ],
      );
    }

    blocTest<WeatherBloc, WeatherState>(
      'returns to noLocation for any other failure',
      setUp: () =>
          when(request.call)
              .thenAnswer((_) async => const Result.err(Failure.unknown())),
      build: build,
      seed: () => seed,
      act: (b) => b.add(const WeatherEvent.locationAccessRequested()),
      expect: () => [
        const WeatherState.noLocation(isRequesting: true),
        const WeatherState.noLocation(),
      ],
    );

    for (final (label, state) in [
      ('initial', const WeatherState.initial()),
      ('loading', const WeatherState.loading()),
      ('loaded', loaded(fresh)),
      ('error', const WeatherState.error(Failure.unknown())),
    ]) {
      blocTest<WeatherBloc, WeatherState>(
        'ignores locationAccessRequested from $label',
        build: build,
        seed: () => state,
        act: (b) => b.add(const WeatherEvent.locationAccessRequested()),
        expect: () => <WeatherState>[],
        verify: (_) => verifyNever(request.call),
      );
    }

    blocTest<WeatherBloc, WeatherState>(
      'drops a second locationAccessRequested while one runs',
      setUp: () {
        final gate = Completer<Result<void>>();
        when(request.call).thenAnswer((_) => gate.future);
        addTearDown(() => gate.complete(const Result.success(null)));
      },
      build: build,
      seed: () => seed,
      act: (b) async {
        b
          ..add(const WeatherEvent.locationAccessRequested())
          ..add(const WeatherEvent.locationAccessRequested());
        await Future<void>.delayed(Duration.zero);
      },
      verify: (_) => verify(request.call).called(1),
    );
  });

  group('homeCityPicked', () {
    blocTest<WeatherBloc, WeatherState>(
      'saves the picked home city and loads it',
      setUp: () => source(home),
      build: build,
      act: (b) => b.add(const WeatherEvent.homeCityPicked(pune)),
      expect: () => [const WeatherState.loading(), loaded(fresh)],
      verify: (_) => verifyInOrder([() => setHome(pune), resolve.call]),
    );

    blocTest<WeatherBloc, WeatherState>(
      'loads even when saving the home city fails',
      setUp: () {
        source(home);
        when(() => setHome(any()))
            .thenAnswer((_) async => const Result.err(Failure.cache()));
      },
      build: build,
      act: (b) => b.add(const WeatherEvent.homeCityPicked(pune)),
      expect: () => [const WeatherState.loading(), loaded(fresh)],
    );
  });

  group('settings events', () {
    blocTest<WeatherBloc, WeatherState>(
      'opens app settings and emits nothing',
      build: build,
      act: (b) => b.add(const WeatherEvent.appSettingsRequested()),
      expect: () => <WeatherState>[],
      verify: (_) => verify(appSettings.call).called(1),
    );

    blocTest<WeatherBloc, WeatherState>(
      'opens location settings and emits nothing, even on an Err',
      setUp: () =>
          when(locationSettings.call)
              .thenAnswer((_) async => const Result.err(Failure.unknown())),
      build: build,
      act: (b) => b.add(const WeatherEvent.locationSettingsRequested()),
      expect: () => <WeatherState>[],
      verify: (_) => verify(locationSettings.call).called(1),
    );

    blocTest<WeatherBloc, WeatherState>(
      'emits nothing when no event is added',
      build: build,
      expect: () => <WeatherState>[],
    );
  });

  group('city target', () {
    final staleBundle = fresh.copyWith(
      fetchedAt: now.subtract(const Duration(minutes: 11)),
    );
    final cityState = loaded;

    blocTest<WeatherBloc, WeatherState>(
      'emits [loading, loaded(fresh)] for a city with no cache',
      build: buildCity,
      act: (b) => b.add(const WeatherEvent.requested()),
      expect: () => [const WeatherState.loading(), cityState(fresh)],
    );

    blocTest<WeatherBloc, WeatherState>(
      'emits [loading, loaded(cached, refreshing), loaded(fresh)] for a city '
      'when a cache exists and the fetch succeeds',
      setUp: () => cache(cachedBundle),
      build: buildCity,
      act: (b) => b.add(const WeatherEvent.requested()),
      expect: () => [
        const WeatherState.loading(),
        cityState(cachedBundle.copyWith(city: pune), refreshing: true),
        cityState(fresh),
      ],
    );

    blocTest<WeatherBloc, WeatherState>(
      'keeps the cached bundle restamped with refreshFailure when the city '
      'fetch fails after a cache hit',
      setUp: () {
        cache(cachedBundle);
        when(() => fetch(any()))
            .thenAnswer((_) async => const Result.err(Failure.network()));
      },
      build: buildCity,
      act: (b) => b.add(const WeatherEvent.requested()),
      expect: () => [
        const WeatherState.loading(),
        cityState(cachedBundle.copyWith(city: pune), refreshing: true),
        cityState(
          cachedBundle.copyWith(city: pune).restampedAt(now),
          failure: const Failure.network(),
        ),
      ],
    );

    blocTest<WeatherBloc, WeatherState>(
      'emits [loading, error] when the city fetch fails with no cache',
      setUp: () => when(() => fetch(any())).thenAnswer(
        (_) async => const Result.err(Failure.server(statusCode: 500)),
      ),
      build: buildCity,
      act: (b) => b.add(const WeatherEvent.requested()),
      expect: () => [
        const WeatherState.loading(),
        const WeatherState.error(Failure.server(statusCode: 500)),
      ],
    );

    blocTest<WeatherBloc, WeatherState>(
      'treats a city cache CacheFailure as a miss',
      setUp: () =>
          when(() => cached(any()))
              .thenAnswer((_) async => const Result.err(Failure.cache())),
      build: buildCity,
      act: (b) => b.add(const WeatherEvent.requested()),
      expect: () => [const WeatherState.loading(), cityState(fresh)],
    );

    blocTest<WeatherBloc, WeatherState>(
      'shows the route city name over a cached bundle saved under another '
      'name',
      setUp: () => cache(
        cachedBundle.copyWith(city: pune.copyWith(name: 'Shivajinagar')),
      ),
      build: buildCity,
      act: (b) => b.add(const WeatherEvent.requested()),
      verify: (_) {},
      expect: () => [
        const WeatherState.loading(),
        cityState(cachedBundle.copyWith(city: pune), refreshing: true),
        cityState(fresh),
      ],
    );

    blocTest<WeatherBloc, WeatherState>(
      'reads the cache and fetches with the route city coordinates',
      build: buildCity,
      act: (b) => b.add(const WeatherEvent.requested()),
      verify: (_) {
        verify(() => cached(Coordinates(lat: pune.lat, lon: pune.lon)))
            .called(1);
        verify(() => fetch(pune)).called(1);
      },
    );

    blocTest<WeatherBloc, WeatherState>(
      'never resolves the device location for a city target',
      build: buildCity,
      seed: () => cityState(fresh),
      act: (b) => b
        ..add(const WeatherEvent.requested())
        ..add(const WeatherEvent.refreshed()),
      verify: (_) {
        verifyNever(resolve.call);
        verifyNever(() => geocode(any()));
      },
    );

    blocTest<WeatherBloc, WeatherState>(
      'emits [loaded(refreshing), loaded(fresh)] on a city refresh',
      build: buildCity,
      seed: () => cityState(cachedBundle),
      act: (b) => b.add(const WeatherEvent.refreshed()),
      expect: () => [
        cityState(cachedBundle, refreshing: true),
        cityState(fresh),
      ],
    );

    blocTest<WeatherBloc, WeatherState>(
      'keeps the content restamped with NetworkFailure when a city refresh '
      'fails',
      setUp: () =>
          when(() => fetch(any()))
              .thenAnswer((_) async => const Result.err(Failure.network())),
      build: buildCity,
      seed: () => cityState(staleBundle),
      act: (b) => b.add(const WeatherEvent.refreshed()),
      expect: () => [
        cityState(staleBundle, refreshing: true),
        cityState(
          staleBundle.restampedAt(now),
          failure: const Failure.network(),
        ),
      ],
      verify: (b) => expect((b.state as WeatherLoaded).bundle.isStale, isTrue),
    );

    blocTest<WeatherBloc, WeatherState>(
      'does not read the cache on a city refresh',
      build: buildCity,
      seed: () => cityState(fresh),
      act: (b) => b.add(const WeatherEvent.refreshed()),
      verify: (_) => verifyNever(() => cached(any())),
    );

    blocTest<WeatherBloc, WeatherState>(
      'drops a second refresh for a city while one is running',
      setUp: () {
        final completer = Completer<Result<WeatherBundle>>();
        when(() => fetch(any())).thenAnswer((_) => completer.future);
        addTearDown(() => completer.complete(Result.success(fresh)));
      },
      build: buildCity,
      seed: () => cityState(fresh),
      act: (b) => b
        ..add(const WeatherEvent.refreshed())
        ..add(const WeatherEvent.refreshed()),
      verify: (_) => verify(() => fetch(any())).called(1),
    );

    blocTest<WeatherBloc, WeatherState>(
      'does nothing on a city refresh from initial',
      build: buildCity,
      act: (b) => b.add(const WeatherEvent.refreshed()),
      expect: () => <WeatherState>[],
    );

    blocTest<WeatherBloc, WeatherState>(
      'does nothing on a city refresh from loading',
      build: buildCity,
      seed: () => const WeatherState.loading(),
      act: (b) => b.add(const WeatherEvent.refreshed()),
      expect: () => <WeatherState>[],
    );

    blocTest<WeatherBloc, WeatherState>(
      'does nothing on a city refresh from error',
      build: buildCity,
      seed: () => const WeatherState.error(Failure.network()),
      act: (b) => b.add(const WeatherEvent.refreshed()),
      expect: () => <WeatherState>[],
    );

    blocTest<WeatherBloc, WeatherState>(
      'ignores locationAccessRequested for a city target',
      build: buildCity,
      seed: () => const WeatherState.noLocation(),
      act: (b) => b.add(const WeatherEvent.locationAccessRequested()),
      expect: () => <WeatherState>[],
      verify: (_) => verifyNever(request.call),
    );

    blocTest<WeatherBloc, WeatherState>(
      'ignores homeCityPicked for a city target',
      build: buildCity,
      act: (b) => b.add(const WeatherEvent.homeCityPicked(pune)),
      expect: () => <WeatherState>[],
      verify: (_) => verifyNever(() => setHome(any())),
    );

    blocTest<WeatherBloc, WeatherState>(
      'ignores appSettingsRequested and locationSettingsRequested for a '
      'city target',
      build: buildCity,
      act: (b) => b
        ..add(const WeatherEvent.appSettingsRequested())
        ..add(const WeatherEvent.locationSettingsRequested()),
      expect: () => <WeatherState>[],
      verify: (_) {
        verifyNever(appSettings.call);
        verifyNever(locationSettings.call);
      },
    );

    blocTest<WeatherBloc, WeatherState>(
      'restarts the city load when requested again',
      setUp: () {
        final completer = Completer<Result<WeatherBundle>>();
        var calls = 0;
        when(() => fetch(any())).thenAnswer((_) {
          calls++;
          return calls == 1
              ? completer.future
              : Future.value(Result.success(fresh));
        });
        addTearDown(() => completer.complete(Result.success(cachedBundle)));
      },
      build: buildCity,
      act: (b) => b
        ..add(const WeatherEvent.requested())
        ..add(const WeatherEvent.requested()),
      verify: (b) => expect(b.state, cityState(fresh)),
    );
  });
}
