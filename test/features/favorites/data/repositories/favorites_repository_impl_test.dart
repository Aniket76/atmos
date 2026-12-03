import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:weather_app/core/error/exceptions.dart';
import 'package:weather_app/core/error/failures.dart';
import 'package:weather_app/core/error/result.dart';
import 'package:weather_app/core/monitoring/app_logger.dart';
import 'package:weather_app/core/storage/database/app_database.dart';
import 'package:weather_app/features/favorites/data/datasources/favorites_local_data_source.dart';
import 'package:weather_app/features/favorites/data/repositories/favorites_repository_impl.dart';

import '../../../../helpers/fake_clock.dart';
import '../../../../helpers/favorites_fixtures.dart';
import '../../../../helpers/weather_fixtures.dart';

class _MockLocal extends Mock implements FavoritesLocalDataSource;

class _MockLogger extends Mock implements AppLogger;

void main() {
  late _MockLocal local;
  late _MockLogger logger;
  late FakeClock clock;
  late FavoritesRepositoryImpl repository;

  setUpAll(() => registerFallbackValue(DateTime(2026)));

  setUp(() {
    local = _MockLocal();
    logger = _MockLogger();
    clock = FakeClock(DateTime.utc(2026, 12, 3, 6));
    repository = FavoritesRepositoryImpl(local, clock, logger);
  });

  test('add writes the city fields with addedAt from the clock', () async {
    when(
      () => local.insert(
        name: any(named: 'name'),
        state: any(named: 'state'),
        country: any(named: 'country'),
        lat: any(named: 'lat'),
        lon: any(named: 'lon'),
        addedAt: any(named: 'addedAt'),
      ),
    ).thenAnswer((_) async {});

    final result = await repository.add(pune);

    expect(result, const Result<void>.success(null));
    verify(
      () => local.insert(
        name: 'Pune',
        state: 'Maharashtra',
        country: 'IN',
        lat: pune.lat,
        lon: pune.lon,
        addedAt: DateTime.utc(2026, 12, 3, 6),
      ),
    ).called(1);
  });

  test('add, remove and count return CacheFailure on CacheException', () async {
    when(
      () => local.insert(
        name: any(named: 'name'),
        state: any(named: 'state'),
        country: any(named: 'country'),
        lat: any(named: 'lat'),
        lon: any(named: 'lon'),
        addedAt: any(named: 'addedAt'),
      ),
    ).thenThrow(const CacheException('x'));
    when(() => local.delete(any(), any())).thenThrow(const CacheException('x'));
    when(local.count).thenThrow(const CacheException('x'));

    expect(await repository.add(pune), const Result<void>.err(Failure.cache()));
    expect(
      await repository.remove(pune),
      const Result<void>.err(Failure.cache()),
    );
    expect(await repository.count(), const Result<int>.err(Failure.cache()));
  });

  test('count returns the data source count', () async {
    when(local.count).thenAnswer((_) async => 4);

    expect(await repository.count(), const Result<int>.success(4));
  });

  test('remove deletes by exact coordinates', () async {
    when(() => local.delete(any(), any())).thenAnswer((_) async {});

    final result = await repository.remove(pune);

    expect(result, const Result<void>.success(null));
    verify(() => local.delete(pune.lat, pune.lon)).called(1);
  });

  test('watchIsFavorite passes values through for the city coordinates', () {
    when(() => local.watchIsFavorite(pune.lat, pune.lon))
        .thenAnswer((_) => Stream.fromIterable([false, true]));

    expect(repository.watchIsFavorite(pune), emitsInOrder([false, true]));
  });

  test('watchCount passes values through', () {
    when(local.watchCount).thenAnswer((_) => Stream.fromIterable([0, 2]));

    expect(repository.watchCount(), emitsInOrder([0, 2]));
  });

  test('logs a stream exception and keeps the stream alive', () async {
    final controller = StreamController<bool>();
    when(() => local.watchIsFavorite(pune.lat, pune.lon))
        .thenAnswer((_) => controller.stream);
    final values = <bool>[];
    final errors = <Object>[];
    final subscription = repository
        .watchIsFavorite(pune)
        .listen(values.add, onError: errors.add);

    controller
      ..add(true)
      ..addError(const CacheException('x'))
      ..add(false);
    await pumpEventQueue();
    await subscription.cancel();
    await controller.close();

    expect(values, [true, false]);
    expect(errors, isEmpty);
    verify(() => logger.error(any(), any(), any())).called(1);
  });

  test('lets a stream Error through', () async {
    final controller = StreamController<int>();
    when(local.watchCount).thenAnswer((_) => controller.stream);
    final errors = <Object>[];
    final subscription = repository.watchCount().listen(
      (_) {},
      onError: errors.add,
    );

    controller.addError(StateError('bug'));
    await pumpEventQueue();
    await subscription.cancel();
    await controller.close();

    expect(errors.single, isA<StateError>());
    verifyNever(() => logger.error(any(), any(), any()));
  });

  FavoriteRow row(String name, double lat, int sortOrder) => FavoriteRow(
    id: sortOrder + 1,
    name: name,
    country: 'IN',
    lat: lat,
    lon: 70,
    addedAt: DateTime.utc(2026, 12, 3, 6),
    sortOrder: sortOrder,
  );

  test('watchAll maps rows to FavoriteCity in order', () async {
    when(local.watchAll).thenAnswer(
      (_) => Stream.value([row('Pune', 18, 0), row('Mumbai', 19, 1)]),
    );

    final list = await repository.watchAll().first;

    expect(list.map((f) => f.city.name), ['Pune', 'Mumbai']);
    expect(list.map((f) => f.sortOrder), [0, 1]);
  });

  test('watchAll logs a stream exception and keeps the stream alive', () async {
    final controller = StreamController<List<FavoriteRow>>();
    when(local.watchAll).thenAnswer((_) => controller.stream);
    final values = <int>[];
    final errors = <Object>[];
    final subscription = repository.watchAll().listen(
      (list) => values.add(list.length),
      onError: errors.add,
    );

    controller
      ..add([row('Pune', 18, 0)])
      ..addError(const CacheException('x'))
      ..add([]);
    await pumpEventQueue();
    await subscription.cancel();
    await controller.close();

    expect(values, [1, 0]);
    expect(errors, isEmpty);
    verify(() => logger.error(any(), any(), any())).called(1);
  });

  test('reorder passes the coordinates in order', () async {
    when(() => local.reorder(any())).thenAnswer((_) async {});

    final result = await repository.reorder([mumbai, pune]);

    expect(result, const Result<void>.success(null));
    verify(
      () => local.reorder([
        (lat: mumbai.lat, lon: mumbai.lon),
        (lat: pune.lat, lon: pune.lon),
      ]),
    ).called(1);
  });

  test('reorder and restore return CacheFailure on CacheException', () async {
    when(() => local.reorder(any())).thenThrow(const CacheException('x'));
    when(
      () => local.restore(
        name: any(named: 'name'),
        state: any(named: 'state'),
        country: any(named: 'country'),
        lat: any(named: 'lat'),
        lon: any(named: 'lon'),
        addedAt: any(named: 'addedAt'),
        sortOrder: any(named: 'sortOrder'),
      ),
    ).thenThrow(const CacheException('x'));

    expect(
      await repository.reorder([pune]),
      const Result<void>.err(Failure.cache()),
    );
    expect(
      await repository.restore(favorite(pune)),
      const Result<void>.err(Failure.cache()),
    );
  });

  test(
    'restore writes the original addedAt and sortOrder, not the clock',
    () async {
      clock.time = DateTime.utc(2027);
      when(
        () => local.restore(
          name: any(named: 'name'),
          state: any(named: 'state'),
          country: any(named: 'country'),
          lat: any(named: 'lat'),
          lon: any(named: 'lon'),
          addedAt: any(named: 'addedAt'),
          sortOrder: any(named: 'sortOrder'),
        ),
      ).thenAnswer((_) async {});
      final removed = favorite(
        mumbai,
        sortOrder: 2,
        addedAt: DateTime.utc(2026, 11, 20, 8),
      );

      final result = await repository.restore(removed);

      expect(result, const Result<void>.success(null));
      verify(
        () => local.restore(
          name: 'Mumbai',
          state: 'Maharashtra',
          country: 'IN',
          lat: mumbai.lat,
          lon: mumbai.lon,
          addedAt: DateTime.utc(2026, 11, 20, 8),
          sortOrder: 2,
        ),
      ).called(1);
    },
  );
}
