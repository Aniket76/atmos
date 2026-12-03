import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:weather_app/core/error/exceptions.dart';
import 'package:weather_app/core/error/failures.dart';
import 'package:weather_app/core/error/result.dart';
import 'package:weather_app/core/monitoring/app_logger.dart';
import 'package:weather_app/features/favorites/data/datasources/favorites_local_data_source.dart';
import 'package:weather_app/features/favorites/data/repositories/favorites_repository_impl.dart';

import '../../../../helpers/fake_clock.dart';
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
}
