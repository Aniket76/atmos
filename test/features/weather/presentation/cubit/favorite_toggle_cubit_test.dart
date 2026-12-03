import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:weather_app/core/error/failures.dart';
import 'package:weather_app/core/error/result.dart';
import 'package:weather_app/features/favorites/domain/entities/add_favorite_outcome.dart';
import 'package:weather_app/features/favorites/domain/usecases/add_favorite_use_case.dart';
import 'package:weather_app/features/favorites/domain/usecases/remove_favorite_use_case.dart';
import 'package:weather_app/features/favorites/domain/usecases/watch_favorites_count_use_case.dart';
import 'package:weather_app/features/favorites/domain/usecases/watch_is_favorite_use_case.dart';
import 'package:weather_app/features/weather/presentation/cubit/favorite_toggle_cubit.dart';
import 'package:weather_app/features/weather/presentation/cubit/favorite_toggle_state.dart';

import '../../../../helpers/weather_fixtures.dart';

class _MockWatchIsFavorite extends Mock implements WatchIsFavorite;

class _MockWatchCount extends Mock implements WatchFavoritesCount;

class _MockAdd extends Mock implements AddFavorite;

class _MockRemove extends Mock implements RemoveFavorite;

void main() {
  late _MockWatchIsFavorite watchIsFavorite;
  late _MockWatchCount watchCount;
  late _MockAdd add;
  late _MockRemove remove;
  late StreamController<bool> favorites;
  late StreamController<int> counts;

  setUpAll(() => registerFallbackValue(pune));

  setUp(() {
    watchIsFavorite = _MockWatchIsFavorite();
    watchCount = _MockWatchCount();
    add = _MockAdd();
    remove = _MockRemove();
    favorites = StreamController<bool>.broadcast();
    counts = StreamController<int>.broadcast();
    when(() => watchIsFavorite(any())).thenAnswer((_) => favorites.stream);
    when(watchCount.call).thenAnswer((_) => counts.stream);
    when(() => add(any())).thenAnswer(
      (_) async =>
          const Result<AddFavoriteOutcome>.success(AddFavoriteOutcome.added),
    );
    when(() => remove(any()))
        .thenAnswer((_) async => const Result<void>.success(null));
  });

  tearDown(() async {
    await favorites.close();
    await counts.close();
  });

  FavoriteToggleCubit build() =>
      FavoriteToggleCubit(watchIsFavorite, watchCount, add, remove, pune);

  FavoriteToggleState ready({
    bool isFavorite = false,
    bool isAtLimit = false,
    bool isUpdating = false,
    FavoriteToggleNotice? notice,
  }) => FavoriteToggleState.ready(
    isFavorite: isFavorite,
    isAtLimit: isAtLimit,
    isUpdating: isUpdating,
    notice: notice,
  );

  /// Starts the cubit with both streams emitting their first values.
  Future<void> begin(
    FavoriteToggleCubit cubit, {
    bool isFavorite = false,
    int count = 0,
  }) async {
    cubit.start();
    favorites.add(isFavorite);
    counts.add(count);
    await pumpEventQueue();
  }

  test('starts loading', () async {
    final cubit = build();
    addTearDown(cubit.close);

    expect(cubit.state, const FavoriteToggleState.loading());
  });

  blocTest<FavoriteToggleCubit, FavoriteToggleState>(
    'stays loading until both streams emit',
    build: build,
    act: (c) async {
      c.start();
      favorites.add(true);
      await pumpEventQueue();
    },
    expect: () => <FavoriteToggleState>[],
  );

  blocTest<FavoriteToggleCubit, FavoriteToggleState>(
    'emits ready(false, false) once both streams emit',
    build: build,
    act: begin,
    expect: () => [ready()],
  );

  blocTest<FavoriteToggleCubit, FavoriteToggleState>(
    'follows isFavorite from the stream',
    build: build,
    act: (c) async {
      await begin(c);
      favorites.add(true);
      await pumpEventQueue();
    },
    expect: () => [ready(), ready(isFavorite: true)],
  );

  blocTest<FavoriteToggleCubit, FavoriteToggleState>(
    'marks isAtLimit at a count of 10, not 9',
    build: build,
    act: (c) async {
      await begin(c, count: 9);
      counts.add(10);
      await pumpEventQueue();
    },
    expect: () => [ready(), ready(isAtLimit: true)],
  );

  blocTest<FavoriteToggleCubit, FavoriteToggleState>(
    'adds on toggle and flips only when the stream emits',
    build: build,
    act: (c) async {
      await begin(c);
      await c.toggle();
      favorites.add(true);
      await pumpEventQueue();
    },
    expect: () => [
      ready(),
      ready(isUpdating: true),
      ready(),
      ready(isFavorite: true),
    ],
    verify: (_) => verify(() => add(pune)).called(1),
  );

  blocTest<FavoriteToggleCubit, FavoriteToggleState>(
    'removes on toggle when it is a favourite',
    build: build,
    act: (c) async {
      await begin(c, isFavorite: true);
      await c.toggle();
    },
    expect: () => [
      ready(isFavorite: true),
      ready(isFavorite: true, isUpdating: true),
      ready(isFavorite: true),
    ],
    verify: (_) => verify(() => remove(pune)).called(1),
  );

  blocTest<FavoriteToggleCubit, FavoriteToggleState>(
    'shows limitReached without calling AddFavorite at the limit',
    build: build,
    act: (c) async {
      await begin(c, count: 10);
      await c.toggle();
    },
    expect: () => [
      ready(isAtLimit: true),
      ready(isAtLimit: true, notice: const FavoriteToggleNotice.limitReached()),
    ],
    verify: (_) => verifyNever(() => add(any())),
  );

  blocTest<FavoriteToggleCubit, FavoriteToggleState>(
    'sets limitReached again on a second tap at the limit',
    build: build,
    act: (c) async {
      await begin(c, count: 10);
      await c.toggle();
      await c.toggle();
    },
    expect: () => [
      ready(isAtLimit: true),
      ready(isAtLimit: true, notice: const FavoriteToggleNotice.limitReached()),
      ready(isAtLimit: true),
      ready(isAtLimit: true, notice: const FavoriteToggleNotice.limitReached()),
    ],
  );

  blocTest<FavoriteToggleCubit, FavoriteToggleState>(
    'shows limitReached when AddFavorite reports it',
    setUp: () => when(() => add(any())).thenAnswer(
      (_) async => const Result<AddFavoriteOutcome>.success(
        AddFavoriteOutcome.limitReached,
      ),
    ),
    build: build,
    act: (c) async {
      await begin(c, count: 9);
      await c.toggle();
    },
    expect: () => [
      ready(),
      ready(isUpdating: true),
      ready(notice: const FavoriteToggleNotice.limitReached()),
    ],
  );

  blocTest<FavoriteToggleCubit, FavoriteToggleState>(
    'shows failed with the failure when add fails',
    setUp: () => when(() => add(any())).thenAnswer(
      (_) async => const Result<AddFavoriteOutcome>.err(Failure.cache()),
    ),
    build: build,
    act: (c) async {
      await begin(c);
      await c.toggle();
    },
    expect: () => [
      ready(),
      ready(isUpdating: true),
      ready(notice: const FavoriteToggleNotice.failed(Failure.cache())),
    ],
  );

  blocTest<FavoriteToggleCubit, FavoriteToggleState>(
    'shows failed with the failure when remove fails',
    setUp: () =>
        when(() => remove(any()))
            .thenAnswer((_) async => const Result<void>.err(Failure.cache())),
    build: build,
    act: (c) async {
      await begin(c, isFavorite: true);
      await c.toggle();
    },
    expect: () => [
      ready(isFavorite: true),
      ready(isFavorite: true, isUpdating: true),
      ready(
        isFavorite: true,
        notice: const FavoriteToggleNotice.failed(Failure.cache()),
      ),
    ],
  );

  blocTest<FavoriteToggleCubit, FavoriteToggleState>(
    'ignores toggle while an update runs',
    setUp: () {
      final completer = Completer<Result<AddFavoriteOutcome>>();
      when(() => add(any())).thenAnswer((_) => completer.future);
      addTearDown(
        () => completer.complete(
          const Result<AddFavoriteOutcome>.success(AddFavoriteOutcome.added),
        ),
      );
    },
    build: build,
    act: (c) async {
      await begin(c);
      unawaited(c.toggle());
      await c.toggle();
    },
    verify: (_) => verify(() => add(any())).called(1),
  );

  blocTest<FavoriteToggleCubit, FavoriteToggleState>(
    'ignores toggle while loading',
    build: build,
    act: (c) => c.toggle(),
    expect: () => <FavoriteToggleState>[],
    verify: (_) {
      verifyNever(() => add(any()));
      verifyNever(() => remove(any()));
    },
  );

  blocTest<FavoriteToggleCubit, FavoriteToggleState>(
    'clears the notice on the next stream update',
    setUp: () => when(() => add(any())).thenAnswer(
      (_) async => const Result<AddFavoriteOutcome>.err(Failure.cache()),
    ),
    build: build,
    act: (c) async {
      await begin(c);
      await c.toggle();
      counts.add(1);
      await pumpEventQueue();
    },
    verify: (c) => expect(c.state, ready()),
  );

  blocTest<FavoriteToggleCubit, FavoriteToggleState>(
    'removes at the limit when it is a favourite',
    build: build,
    act: (c) async {
      await begin(c, isFavorite: true, count: 10);
      await c.toggle();
    },
    verify: (_) {
      verify(() => remove(pune)).called(1);
      verifyNever(() => add(any()));
    },
  );

  test('cancels both subscriptions on close', () async {
    final cubit = build()..start();
    expect(favorites.hasListener, isTrue);
    expect(counts.hasListener, isTrue);

    await cubit.close();

    expect(favorites.hasListener, isFalse);
    expect(counts.hasListener, isFalse);
  });

  test('closing before start does not throw', () async {
    await expectLater(build().close(), completes);
  });

  test('emits nothing after close when a use case completes late', () async {
    final completer = Completer<Result<AddFavoriteOutcome>>();
    when(() => add(any())).thenAnswer((_) => completer.future);
    final cubit = build();
    await begin(cubit);
    final emitted = <FavoriteToggleState>[];
    final subscription = cubit.stream.listen(emitted.add);

    final toggling = cubit.toggle();
    await pumpEventQueue();
    await cubit.close();
    completer.complete(
      const Result<AddFavoriteOutcome>.success(AddFavoriteOutcome.added),
    );
    await toggling;
    await subscription.cancel();

    expect(emitted, [ready(isUpdating: true)]);
  });
}
