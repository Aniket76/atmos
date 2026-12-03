import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:weather_app/core/error/failures.dart';
import 'package:weather_app/core/error/result.dart';
import 'package:weather_app/core/location/coordinates.dart';
import 'package:weather_app/features/favorites/domain/entities/add_favorite_outcome.dart';
import 'package:weather_app/features/favorites/domain/entities/favorite_city.dart';
import 'package:weather_app/features/favorites/domain/usecases/refresh_favorites_weather_use_case.dart';
import 'package:weather_app/features/favorites/domain/usecases/remove_favorite_use_case.dart';
import 'package:weather_app/features/favorites/domain/usecases/reorder_favorites_use_case.dart';
import 'package:weather_app/features/favorites/domain/usecases/restore_favorite_use_case.dart';
import 'package:weather_app/features/favorites/domain/usecases/watch_favorites_use_case.dart';
import 'package:weather_app/features/favorites/presentation/cubit/favorite_item.dart';
import 'package:weather_app/features/favorites/presentation/cubit/favorites_cubit.dart';
import 'package:weather_app/features/favorites/presentation/cubit/favorites_state.dart';
import 'package:weather_app/features/location/domain/entities/city.dart';
import 'package:weather_app/features/weather/domain/entities/weather_bundle.dart';
import 'package:weather_app/features/weather/domain/usecases/get_cached_weather_use_case.dart';

import '../../../../helpers/fake_clock.dart';
import '../../../../helpers/favorites_fixtures.dart';
import '../../../../helpers/search_fixtures.dart';
import '../../../../helpers/weather_fixtures.dart';

class _MockWatchFavorites extends Mock implements WatchFavorites;

class _MockGetCachedWeather extends Mock implements GetCachedWeather;

class _MockRefresh extends Mock implements RefreshFavoritesWeather;

class _MockRemove extends Mock implements RemoveFavorite;

class _MockRestore extends Mock implements RestoreFavorite;

class _MockReorder extends Mock implements ReorderFavorites;

typedef _Refreshed = Map<City, Result<WeatherBundle>>;

void main() {
  late _MockWatchFavorites watch;
  late _MockGetCachedWeather getCached;
  late _MockRefresh refresh;
  late _MockRemove remove;
  late _MockRestore restore;
  late _MockReorder reorder;
  late FakeClock clock;
  late StreamController<List<FavoriteCity>> controller;

  final a = favorite(pune);
  final b = favorite(mumbai, sortOrder: 1);
  final c = favorite(london, sortOrder: 2);

  WeatherBundle weatherFor(City city, {bool stale = false}) =>
      bundle().copyWith(
        city: city,
        fetchedAt: stale
            ? DateTime.utc(2026, 12, 3, 5)
            : DateTime.utc(2026, 12, 3, 6),
        isStale: stale,
      );

  void stubCache(City city, WeatherBundle? weather) =>
      when(() => getCached(Coordinates(lat: city.lat, lon: city.lon)))
          .thenAnswer((_) async => Result<WeatherBundle?>.success(weather));

  FavoriteItem item(
    FavoriteCity f, {
    WeatherBundle? weather,
    bool isLoading = false,
    Failure? failure,
  }) => FavoriteItem(
    favorite: f,
    weather: weather,
    isLoading: isLoading,
    refreshFailure: failure,
  );

  FavoritesState loaded(
    List<FavoriteItem> items, {
    bool isRefreshing = false,
    FavoritesNotice? notice,
    DateTime? now,
  }) => FavoritesState.loaded(
    items: items,
    now: now ?? clock.time,
    isRefreshing: isRefreshing,
    notice: notice,
  );

  Result<WeatherBundle> ok(City city) =>
      Result<WeatherBundle>.success(weatherFor(city));

  FavoritesCubit build() => FavoritesCubit(
    watch,
    getCached,
    refresh,
    remove,
    restore,
    reorder,
    clock,
  );

  setUpAll(() {
    registerFallbackValue(const Coordinates(lat: 0, lon: 0));
    registerFallbackValue(pune);
    registerFallbackValue(a);
    registerFallbackValue(<City>[]);
  });

  setUp(() {
    watch = _MockWatchFavorites();
    getCached = _MockGetCachedWeather();
    refresh = _MockRefresh();
    remove = _MockRemove();
    restore = _MockRestore();
    reorder = _MockReorder();
    clock = FakeClock(DateTime.utc(2026, 12, 3, 6));
    controller = StreamController<List<FavoriteCity>>();
    when(watch.call).thenAnswer((_) => controller.stream);
    when(() => remove(any()))
        .thenAnswer((_) async => const Result<void>.success(null));
    when(() => reorder(any()))
        .thenAnswer((_) async => const Result<void>.success(null));
    stubCache(pune, weatherFor(pune));
    stubCache(mumbai, weatherFor(mumbai));
    stubCache(london, weatherFor(london));
  });

  // Not awaited: close() only completes once a listener has been attached,
  // and the "still loading" tests never start the cubit.
  tearDown(() => unawaited(controller.close()));

  group('start', () {
    blocTest<FavoritesCubit, FavoritesState>(
      'emits loaded([]) for no favourites and refreshes nothing',
      build: build,
      act: (cubit) async {
        cubit.start();
        controller.add([]);
        await pumpEventQueue();
      },
      expect: () => [loaded([])],
      verify: (_) => verifyNever(() => refresh(any())),
    );

    blocTest<FavoritesCubit, FavoritesState>(
      'emits fresh cached favourites once and refreshes nothing',
      build: build,
      act: (cubit) async {
        cubit.start();
        controller.add([a, b]);
        await pumpEventQueue();
      },
      expect: () => [
        loaded([
          item(a, weather: weatherFor(pune)),
          item(b, weather: weatherFor(mumbai)),
        ]),
      ],
      verify: (_) => verifyNever(() => refresh(any())),
    );

    blocTest<FavoritesCubit, FavoritesState>(
      'emits [loaded(stale, loading), loaded(fresh, fresh)] and refreshes only '
      'stale or missing favourites on start',
      setUp: () {
        stubCache(pune, weatherFor(pune, stale: true));
        stubCache(mumbai, null);
        when(() => refresh([pune, mumbai])).thenAnswer(
          (_) async => <City, Result<WeatherBundle>>{
            pune: ok(pune),
            mumbai: ok(mumbai),
          },
        );
      },
      build: build,
      act: (cubit) async {
        cubit.start();
        controller.add([a, b, c]);
        await pumpEventQueue();
      },
      expect: () => [
        loaded([
          item(a, weather: weatherFor(pune, stale: true)),
          item(b, isLoading: true),
          item(c, weather: weatherFor(london)),
        ]),
        loaded([
          item(a, weather: weatherFor(pune)),
          item(b, weather: weatherFor(mumbai)),
          item(c, weather: weatherFor(london)),
        ]),
      ],
      verify: (_) => verify(() => refresh([pune, mumbai])).called(1),
    );

    blocTest<FavoritesCubit, FavoritesState>(
      'marks a favourite unavailable when its fetch on open fails',
      setUp: () {
        stubCache(mumbai, null);
        when(() => refresh([mumbai])).thenAnswer(
          (_) async => <City, Result<WeatherBundle>>{
            mumbai: const Result<WeatherBundle>.err(Failure.server()),
          },
        );
      },
      build: build,
      act: (cubit) async {
        cubit.start();
        controller.add([b]);
        await pumpEventQueue();
      },
      expect: () => [
        loaded([item(b, isLoading: true)]),
        loaded([item(b, failure: const Failure.server())]),
      ],
    );

    blocTest<FavoritesCubit, FavoritesState>(
      'reads the cache only for a favourite added later',
      build: build,
      act: (cubit) async {
        cubit.start();
        controller.add([a, b]);
        await pumpEventQueue();
        controller.add([a, b, c]);
        await pumpEventQueue();
      },
      expect: () => [
        loaded([
          item(a, weather: weatherFor(pune)),
          item(b, weather: weatherFor(mumbai)),
        ]),
        loaded([
          item(a, weather: weatherFor(pune)),
          item(b, weather: weatherFor(mumbai)),
          item(c, weather: weatherFor(london)),
        ]),
      ],
      verify: (_) {
        for (final city in [pune, mumbai, london]) {
          verify(() => getCached(Coordinates(lat: city.lat, lon: city.lon)))
              .called(1);
        }
      },
    );

    blocTest<FavoritesCubit, FavoritesState>(
      'reorders items from the stream without reading the cache again',
      build: build,
      act: (cubit) async {
        cubit.start();
        controller.add([a, b]);
        await pumpEventQueue();
        controller.add([favorite(mumbai), favorite(pune, sortOrder: 1)]);
        await pumpEventQueue();
      },
      skip: 1,
      expect: () => [
        loaded([
          item(favorite(mumbai), weather: weatherFor(mumbai)),
          item(favorite(pune, sortOrder: 1), weather: weatherFor(pune)),
        ]),
      ],
      verify: (_) {
        verify(() => getCached(any())).called(2);
      },
    );

    blocTest<FavoritesCubit, FavoritesState>(
      'fetches a favourite added later that has no cached weather',
      setUp: () {
        stubCache(london, null);
        when(() => refresh([london])).thenAnswer(
          (_) async => <City, Result<WeatherBundle>>{london: ok(london)},
        );
      },
      build: build,
      act: (cubit) async {
        cubit.start();
        controller.add([a]);
        await pumpEventQueue();
        controller.add([a, c]);
        await pumpEventQueue();
      },
      skip: 1,
      expect: () => [
        loaded([item(a, weather: weatherFor(pune)), item(c, isLoading: true)]),
        loaded([
          item(a, weather: weatherFor(pune)),
          item(c, weather: weatherFor(london)),
        ]),
      ],
    );

    blocTest<FavoritesCubit, FavoritesState>(
      'treats a cache read failure as no cache',
      setUp: () {
        when(() => getCached(any())).thenAnswer(
          (_) async => const Result<WeatherBundle?>.err(Failure.cache()),
        );
        when(() => refresh([pune])).thenAnswer(
          (_) async => <City, Result<WeatherBundle>>{pune: ok(pune)},
        );
      },
      build: build,
      act: (cubit) async {
        cubit.start();
        controller.add([a]);
        await pumpEventQueue();
      },
      expect: () => [
        loaded([item(a, isLoading: true)]),
        loaded([item(a, weather: weatherFor(pune))]),
      ],
    );
  });

  group('refreshAll', () {
    Future<void> open(FavoritesCubit cubit, [List<FavoriteCity>? list]) async {
      cubit.start();
      controller.add(list ?? [a, b]);
      await pumpEventQueue();
    }

    final base = [
      item(a, weather: weatherFor(pune)),
      item(b, weather: weatherFor(mumbai)),
    ];

    blocTest<FavoritesCubit, FavoritesState>(
      'emits [refreshing, refreshed] when every fetch succeeds',
      setUp: () => when(() => refresh([pune, mumbai])).thenAnswer(
        (_) async => <City, Result<WeatherBundle>>{
          pune: ok(pune),
          mumbai: ok(mumbai),
        },
      ),
      build: build,
      act: (cubit) async {
        await open(cubit);
        await cubit.refreshAll();
      },
      skip: 1,
      expect: () => [loaded(base, isRefreshing: true), loaded(base)],
    );

    blocTest<FavoritesCubit, FavoritesState>(
      'keeps cached weather and notices offline when every fetch fails with '
      'NetworkFailure',
      setUp: () => when(() => refresh(any())).thenAnswer(
        (_) async => <City, Result<WeatherBundle>>{
          pune: const Result<WeatherBundle>.err(Failure.network()),
          mumbai: const Result<WeatherBundle>.err(Failure.network()),
        },
      ),
      build: build,
      act: (cubit) async {
        await open(cubit);
        await cubit.refreshAll();
      },
      skip: 2,
      expect: () => [
        loaded([
          item(a, weather: weatherFor(pune), failure: const Failure.network()),
          item(
            b,
            weather: weatherFor(mumbai),
            failure: const Failure.network(),
          ),
        ], notice: const FavoritesNotice.offline()),
      ],
    );

    blocTest<FavoritesCubit, FavoritesState>(
      'marks only the city whose fetch failed with ServerFailure, with no '
      'notice',
      setUp: () => when(() => refresh(any())).thenAnswer(
        (_) async => <City, Result<WeatherBundle>>{
          pune: ok(pune),
          mumbai: const Result<WeatherBundle>.err(Failure.server()),
        },
      ),
      build: build,
      act: (cubit) async {
        await open(cubit);
        await cubit.refreshAll();
      },
      skip: 2,
      expect: () => [
        loaded([
          item(a, weather: weatherFor(pune)),
          item(b, weather: weatherFor(mumbai), failure: const Failure.server()),
        ]),
      ],
    );

    blocTest<FavoritesCubit, FavoritesState>(
      'marks failed cities without an offline notice when some succeed',
      setUp: () => when(() => refresh(any())).thenAnswer(
        (_) async => <City, Result<WeatherBundle>>{
          pune: ok(pune),
          mumbai: const Result<WeatherBundle>.err(Failure.network()),
        },
      ),
      build: build,
      act: (cubit) async {
        await open(cubit);
        await cubit.refreshAll();
      },
      skip: 2,
      expect: () => [
        loaded([
          item(a, weather: weatherFor(pune)),
          item(
            b,
            weather: weatherFor(mumbai),
            failure: const Failure.network(),
          ),
        ]),
      ],
    );

    blocTest<FavoritesCubit, FavoritesState>(
      'drops a second refreshAll while one is running',
      build: build,
      act: (cubit) async {
        await open(cubit);
        final pending = Completer<_Refreshed>();
        when(() => refresh(any())).thenAnswer((_) => pending.future);

        final first = cubit.refreshAll();
        final second = cubit.refreshAll();
        pending.complete({pune: ok(pune), mumbai: ok(mumbai)});
        await Future.wait([first, second]);
      },
      verify: (_) => verify(() => refresh(any())).called(1),
    );

    blocTest<FavoritesCubit, FavoritesState>(
      'does nothing for an empty list',
      build: build,
      act: (cubit) async {
        await open(cubit, []);
        await cubit.refreshAll();
      },
      skip: 1,
      expect: () => <FavoritesState>[],
      verify: (_) => verifyNever(() => refresh(any())),
    );

    blocTest<FavoritesCubit, FavoritesState>(
      'does nothing while still loading',
      build: build,
      act: (cubit) => cubit.refreshAll(),
      expect: () => <FavoritesState>[],
      verify: (_) => verifyNever(() => refresh(any())),
    );

    blocTest<FavoritesCubit, FavoritesState>(
      'drops results for a city removed while refreshing',
      build: build,
      act: (cubit) async {
        await open(cubit);
        final pending = Completer<_Refreshed>();
        when(() => refresh(any())).thenAnswer((_) => pending.future);

        final refreshing = cubit.refreshAll();
        await cubit.remove(a);
        pending.complete({pune: ok(pune), mumbai: ok(mumbai)});
        await refreshing;
      },
      verify: (cubit) {
        final state = cubit.state as FavoritesLoaded;
        expect(state.items.map((i) => i.favorite), [b]);
        expect(state.isRefreshing, isFalse);
      },
    );
  });

  group('remove', () {
    Future<void> open(FavoritesCubit cubit) async {
      cubit.start();
      controller.add([a, b]);
      await pumpEventQueue();
    }

    final both = [
      item(a, weather: weatherFor(pune)),
      item(b, weather: weatherFor(mumbai)),
    ];

    blocTest<FavoritesCubit, FavoritesState>(
      'hides the favourite at once, then notices removed',
      build: build,
      act: (cubit) async {
        await open(cubit);
        await cubit.remove(a);
      },
      skip: 1,
      expect: () => [
        loaded([both[1]]),
        loaded([both[1]], notice: FavoritesNotice.removed(a)),
      ],
      verify: (_) => verify(() => remove(pune)).called(1),
    );

    blocTest<FavoritesCubit, FavoritesState>(
      'puts the favourite back and notices failed when RemoveFavorite fails',
      setUp: () =>
          when(() => remove(any()))
              .thenAnswer((_) async => const Result<void>.err(Failure.cache())),
      build: build,
      act: (cubit) async {
        await open(cubit);
        await cubit.remove(a);
      },
      skip: 1,
      expect: () => [
        loaded([both[1]]),
        loaded(both, notice: const FavoritesNotice.failed(Failure.cache())),
      ],
    );

    blocTest<FavoritesCubit, FavoritesState>(
      'keeps a dismissed favourite hidden while its removal is being written',
      build: build,
      act: (cubit) async {
        await open(cubit);
        final pending = Completer<Result<void>>();
        when(() => remove(any())).thenAnswer((_) => pending.future);

        final removing = cubit.remove(a);
        controller.add([a, b]);
        await pumpEventQueue();
        pending.complete(const Result<void>.success(null));
        await removing;
      },
      skip: 1,
      expect: () => [
        loaded([both[1]]),
        loaded([both[1]], notice: FavoritesNotice.removed(a)),
      ],
    );

    blocTest<FavoritesCubit, FavoritesState>(
      'ignores a favourite that is not in the list and ignores remove while '
      'loading',
      build: build,
      act: (cubit) async {
        await cubit.remove(a);
        await open(cubit);
        await cubit.remove(c);
      },
      skip: 1,
      expect: () => <FavoritesState>[],
      verify: (_) => verifyNever(() => remove(any())),
    );
  });

  group('undoRemove', () {
    Future<void> open(FavoritesCubit cubit) async {
      cubit.start();
      controller.add([a, b]);
      await pumpEventQueue();
    }

    blocTest<FavoritesCubit, FavoritesState>(
      'restores a removed favourite through RestoreFavorite on undo',
      setUp: () => when(() => restore(any())).thenAnswer(
        (_) async =>
            const Result<AddFavoriteOutcome>.success(AddFavoriteOutcome.added),
      ),
      build: build,
      act: (cubit) async {
        await open(cubit);
        await cubit.remove(a);
        await cubit.undoRemove(a);
        controller.add([a, b]);
        await pumpEventQueue();
      },
      skip: 3,
      expect: () => [
        loaded([
          item(a, weather: weatherFor(pune)),
          item(b, weather: weatherFor(mumbai)),
        ]),
      ],
      verify: (_) {
        verify(() => restore(a)).called(1);
        verify(() => getCached(Coordinates(lat: pune.lat, lon: pune.lon)))
            .called(1);
      },
    );

    blocTest<FavoritesCubit, FavoritesState>(
      'notices limitReached when the limit was reached meanwhile',
      setUp: () => when(() => restore(any())).thenAnswer(
        (_) async => const Result<AddFavoriteOutcome>.success(
          AddFavoriteOutcome.limitReached,
        ),
      ),
      build: build,
      act: (cubit) async {
        await open(cubit);
        await cubit.undoRemove(a);
      },
      skip: 1,
      expect: () => [
        isA<FavoritesLoaded>().having(
          (s) => s.notice,
          'notice',
          const FavoritesNotice.limitReached(),
        ),
      ],
    );

    blocTest<FavoritesCubit, FavoritesState>(
      'notices failed when RestoreFavorite fails',
      setUp: () => when(() => restore(any())).thenAnswer(
        (_) async => const Result<AddFavoriteOutcome>.err(Failure.cache()),
      ),
      build: build,
      act: (cubit) async {
        await open(cubit);
        await cubit.undoRemove(a);
      },
      skip: 1,
      expect: () => [
        isA<FavoritesLoaded>().having(
          (s) => s.notice,
          'notice',
          const FavoritesNotice.failed(Failure.cache()),
        ),
      ],
    );

    blocTest<FavoritesCubit, FavoritesState>(
      'shows a repeated identical notice again',
      setUp: () => when(() => restore(any())).thenAnswer(
        (_) async => const Result<AddFavoriteOutcome>.success(
          AddFavoriteOutcome.limitReached,
        ),
      ),
      build: build,
      act: (cubit) async {
        await open(cubit);
        await cubit.undoRemove(a);
        await cubit.undoRemove(a);
      },
      skip: 1,
      expect: () => [
        isA<FavoritesLoaded>().having((s) => s.notice, 'notice', isNotNull),
        isA<FavoritesLoaded>().having((s) => s.notice, 'notice', isNull),
        isA<FavoritesLoaded>().having((s) => s.notice, 'notice', isNotNull),
      ],
    );
  });

  group('reorder', () {
    Future<void> open(FavoritesCubit cubit) async {
      cubit.start();
      controller.add([a, b, c]);
      await pumpEventQueue();
    }

    final itemA = item(a, weather: weatherFor(pune));
    final itemB = item(b, weather: weatherFor(mumbai));
    final itemC = item(c, weather: weatherFor(london));

    blocTest<FavoritesCubit, FavoritesState>(
      'emits the moved list and saves it through ReorderFavorites',
      build: build,
      act: (cubit) async {
        await open(cubit);
        await cubit.reorder(0, 1);
      },
      skip: 1,
      expect: () => [
        loaded([itemB, itemA, itemC]),
      ],
      verify: (_) => verify(() => reorder([mumbai, pune, london])).called(1),
    );

    blocTest<FavoritesCubit, FavoritesState>(
      'writes nothing when dropped at the same index',
      build: build,
      act: (cubit) async {
        await open(cubit);
        await cubit.reorder(1, 1);
      },
      skip: 1,
      expect: () => <FavoritesState>[],
      verify: (_) => verifyNever(() => reorder(any())),
    );

    blocTest<FavoritesCubit, FavoritesState>(
      'ignores a reorder while still loading',
      build: build,
      act: (cubit) => cubit.reorder(0, 1),
      expect: () => <FavoritesState>[],
      verify: (_) => verifyNever(() => reorder(any())),
    );

    blocTest<FavoritesCubit, FavoritesState>(
      'snaps back to the saved order when ReorderFavorites fails',
      setUp: () =>
          when(() => reorder(any()))
              .thenAnswer((_) async => const Result<void>.err(Failure.cache())),
      build: build,
      act: (cubit) async {
        await open(cubit);
        await cubit.reorder(0, 1);
      },
      skip: 1,
      expect: () => [
        loaded([itemB, itemA, itemC]),
        loaded([
          itemA,
          itemB,
          itemC,
        ], notice: const FavoritesNotice.failed(Failure.cache())),
      ],
    );

    blocTest<FavoritesCubit, FavoritesState>(
      'applies a stream value that arrived during the write after it settles',
      build: build,
      act: (cubit) async {
        await open(cubit);
        final pending = Completer<Result<void>>();
        when(() => reorder(any())).thenAnswer((_) => pending.future);

        final reordering = cubit.reorder(0, 1);
        controller.add([
          favorite(mumbai),
          favorite(pune, sortOrder: 1),
          favorite(london, sortOrder: 2),
        ]);
        await pumpEventQueue();
        pending.complete(const Result<void>.success(null));
        await reordering;
      },
      skip: 1,
      expect: () => [
        loaded([itemB, itemA, itemC]),
        loaded([
          item(favorite(mumbai), weather: weatherFor(mumbai)),
          item(favorite(pune, sortOrder: 1), weather: weatherFor(pune)),
          item(favorite(london, sortOrder: 2), weather: weatherFor(london)),
        ]),
      ],
    );
  });

  group('cacheReloaded', () {
    blocTest<FavoritesCubit, FavoritesState>(
      're-reads the cache and updates now',
      build: build,
      act: (cubit) async {
        cubit.start();
        controller.add([a, b]);
        await pumpEventQueue();
        clock.time = DateTime.utc(2026, 12, 3, 6, 5);
        final newer = weatherFor(pune)
            .copyWith(fetchedAt: DateTime.utc(2026, 12, 3, 6, 4));
        stubCache(pune, newer);
        stubCache(mumbai, null);
        await cubit.cacheReloaded();
      },
      skip: 1,
      expect: () => [
        loaded([
          item(
            a,
            weather: weatherFor(pune)
                .copyWith(fetchedAt: DateTime.utc(2026, 12, 3, 6, 4)),
          ),
          item(b, weather: weatherFor(mumbai)),
        ], now: DateTime.utc(2026, 12, 3, 6, 5)),
      ],
    );
  });

  test('close cancels the favourites subscription', () async {
    final cubit = build()..start();
    await pumpEventQueue();
    expect(controller.hasListener, isTrue);

    await cubit.close();

    expect(controller.hasListener, isFalse);
  });
}
