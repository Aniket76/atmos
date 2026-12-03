import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:weather_app/core/error/failures.dart';
import 'package:weather_app/core/error/result.dart';
import 'package:weather_app/features/location/domain/entities/city.dart';
import 'package:weather_app/features/settings/domain/usecases/get_home_city_use_case.dart';
import 'package:weather_app/features/settings/domain/usecases/set_home_city_use_case.dart';
import 'package:weather_app/features/settings/presentation/cubit/settings_cubit.dart';
import 'package:weather_app/features/settings/presentation/cubit/settings_state.dart';
import 'package:weather_app/features/weather/domain/usecases/clear_weather_cache_use_case.dart';

import '../../../../helpers/favorites_fixtures.dart';
import '../../../../helpers/weather_fixtures.dart';

class _MockGetHomeCity extends Mock implements GetHomeCity;

class _MockSetHomeCity extends Mock implements SetHomeCity;

class _MockClearWeatherCache extends Mock implements ClearWeatherCache;

void main() {
  const ok = Result<void>.success(null);
  const cacheFailure = Failure.cache();

  late _MockGetHomeCity getHomeCity;
  late _MockSetHomeCity setHomeCity;
  late _MockClearWeatherCache clearWeatherCache;

  setUpAll(() => registerFallbackValue(pune));

  setUp(() {
    getHomeCity = _MockGetHomeCity();
    setHomeCity = _MockSetHomeCity();
    clearWeatherCache = _MockClearWeatherCache();
    when(getHomeCity.call)
        .thenAnswer((_) async => const Result<City?>.success(pune));
    when(() => setHomeCity(any())).thenAnswer((_) async => ok);
    when(clearWeatherCache.call).thenAnswer((_) async => ok);
  });

  SettingsCubit build() =>
      SettingsCubit(getHomeCity, setHomeCity, clearWeatherCache);

  group('start', () {
    blocTest<SettingsCubit, SettingsState>(
      'emits the saved home city on start',
      build: build,
      act: (cubit) => cubit.start(),
      expect: () => [
        const SettingsState(homeCity: pune, isHomeCityLoaded: true),
      ],
    );

    blocTest<SettingsCubit, SettingsState>(
      'emits no city, loaded, when none is saved',
      setUp: () =>
          when(getHomeCity.call)
              .thenAnswer((_) async => const Result<City?>.success(null)),
      build: build,
      act: (cubit) => cubit.start(),
      expect: () => [const SettingsState(isHomeCityLoaded: true)],
    );

    blocTest<SettingsCubit, SettingsState>(
      'emits no city, loaded, and no notice when the read fails',
      setUp: () =>
          when(getHomeCity.call)
              .thenAnswer((_) async => const Result<City?>.err(cacheFailure)),
      build: build,
      act: (cubit) => cubit.start(),
      expect: () => [const SettingsState(isHomeCityLoaded: true)],
    );

    test('does not emit after close', () async {
      final read = Completer<Result<City?>>();
      when(getHomeCity.call).thenAnswer((_) => read.future);
      final cubit = build();

      final started = cubit.start();
      await cubit.close();
      read.complete(const Result<City?>.success(pune));

      await expectLater(started, completes);
    });
  });

  group('homeCityReloaded', () {
    blocTest<SettingsCubit, SettingsState>(
      'emits nothing when the home city is unchanged',
      build: build,
      seed: () => const SettingsState(homeCity: pune, isHomeCityLoaded: true),
      act: (cubit) => cubit.homeCityReloaded(),
      expect: () => <SettingsState>[],
    );

    blocTest<SettingsCubit, SettingsState>(
      'emits the city changed elsewhere',
      setUp: () =>
          when(getHomeCity.call)
              .thenAnswer((_) async => const Result<City?>.success(mumbai)),
      build: build,
      seed: () => const SettingsState(homeCity: pune, isHomeCityLoaded: true),
      act: (cubit) => cubit.homeCityReloaded(),
      expect: () => [
        const SettingsState(homeCity: mumbai, isHomeCityLoaded: true),
      ],
    );
  });

  group('homeCityPicked', () {
    blocTest<SettingsCubit, SettingsState>(
      'saves the picked city through SetHomeCity and shows it',
      build: build,
      seed: () => const SettingsState(homeCity: pune, isHomeCityLoaded: true),
      act: (cubit) => cubit.homeCityPicked(mumbai),
      expect: () => [
        const SettingsState(homeCity: mumbai, isHomeCityLoaded: true),
      ],
      verify: (_) => verify(() => setHomeCity(mumbai)).called(1),
    );

    blocTest<SettingsCubit, SettingsState>(
      'shows a failure notice and the read-back city when SetHomeCity fails',
      setUp: () {
        when(() => setHomeCity(any()))
            .thenAnswer((_) async => const Result<void>.err(cacheFailure));
        when(getHomeCity.call)
            .thenAnswer((_) async => const Result<City?>.success(mumbai));
      },
      build: build,
      seed: () => const SettingsState(homeCity: pune, isHomeCityLoaded: true),
      act: (cubit) => cubit.homeCityPicked(mumbai),
      expect: () => [
        const SettingsState(
          homeCity: mumbai,
          isHomeCityLoaded: true,
          notice: SettingsNotice.failed(cacheFailure),
        ),
      ],
    );

    blocTest<SettingsCubit, SettingsState>(
      'shows a repeated identical failure notice again',
      setUp: () {
        when(() => setHomeCity(any()))
            .thenAnswer((_) async => const Result<void>.err(cacheFailure));
        when(getHomeCity.call)
            .thenAnswer((_) async => const Result<City?>.success(mumbai));
      },
      build: build,
      seed: () => const SettingsState(
        homeCity: mumbai,
        isHomeCityLoaded: true,
        notice: SettingsNotice.failed(cacheFailure),
      ),
      act: (cubit) => cubit.homeCityPicked(mumbai),
      expect: () => [
        const SettingsState(homeCity: mumbai, isHomeCityLoaded: true),
        const SettingsState(
          homeCity: mumbai,
          isHomeCityLoaded: true,
          notice: SettingsNotice.failed(cacheFailure),
        ),
      ],
    );

    blocTest<SettingsCubit, SettingsState>(
      'clears an earlier notice on a successful pick',
      build: build,
      seed: () => const SettingsState(
        homeCity: pune,
        isHomeCityLoaded: true,
        notice: SettingsNotice.failed(cacheFailure),
      ),
      act: (cubit) => cubit.homeCityPicked(mumbai),
      expect: () => [
        const SettingsState(homeCity: mumbai, isHomeCityLoaded: true),
      ],
    );
  });

  group('clearCacheRequested', () {
    blocTest<SettingsCubit, SettingsState>(
      'emits [clearing, cleared with notice] when the cache clears',
      build: build,
      act: (cubit) => cubit.clearCacheRequested(),
      expect: () => [
        const SettingsState(isClearingCache: true),
        const SettingsState(notice: SettingsNotice.cacheCleared()),
      ],
    );

    blocTest<SettingsCubit, SettingsState>(
      'emits [clearing, failed notice] when ClearWeatherCache fails',
      setUp: () =>
          when(clearWeatherCache.call)
              .thenAnswer((_) async => const Result<void>.err(cacheFailure)),
      build: build,
      act: (cubit) => cubit.clearCacheRequested(),
      expect: () => [
        const SettingsState(isClearingCache: true),
        const SettingsState(notice: SettingsNotice.failed(cacheFailure)),
      ],
    );

    test('ignores a second clear while one is running', () async {
      final running = Completer<Result<void>>();
      when(clearWeatherCache.call).thenAnswer((_) => running.future);
      final cubit = build();
      addTearDown(cubit.close);

      final first = cubit.clearCacheRequested();
      await cubit.clearCacheRequested();
      running.complete(ok);
      await first;

      verify(clearWeatherCache.call).called(1);
    });

    test('does not emit after close', () async {
      final running = Completer<Result<void>>();
      when(clearWeatherCache.call).thenAnswer((_) => running.future);
      final cubit = build();

      final cleared = cubit.clearCacheRequested();
      await cubit.close();
      running.complete(ok);

      await expectLater(cleared, completes);
    });
  });
}
