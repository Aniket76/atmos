import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:weather_app/core/error/exceptions.dart';
import 'package:weather_app/core/error/failures.dart';
import 'package:weather_app/core/error/result.dart';
import 'package:weather_app/core/monitoring/app_logger.dart';
import 'package:weather_app/core/storage/database/app_database.dart';
import 'package:weather_app/features/search/data/datasources/recent_searches_local_data_source.dart';
import 'package:weather_app/features/search/data/repositories/recent_searches_repository_impl.dart';
import 'package:weather_app/features/search/domain/entities/recent_search.dart';

import '../../../../helpers/fake_clock.dart';
import '../../../../helpers/search_fixtures.dart';
import '../../../../helpers/weather_fixtures.dart';

class _MockLocal extends Mock implements RecentSearchesLocalDataSource;

class _MockLogger extends Mock implements AppLogger;

void main() {
  late _MockLocal local;
  late _MockLogger logger;
  late FakeClock clock;
  late RecentSearchesRepositoryImpl repository;

  setUpAll(() => registerFallbackValue(DateTime(2026)));

  setUp(() {
    local = _MockLocal();
    logger = _MockLogger();
    clock = FakeClock(DateTime.utc(2026, 12, 3, 6));
    repository = RecentSearchesRepositoryImpl(local, clock, logger);
  });

  RecentSearchRow row(int id, String name, double lat) => RecentSearchRow(
    id: id,
    name: name,
    country: 'IN',
    lat: lat,
    lon: 0,
    searchedAt: clock.time,
  );

  When<Future<void>> stubUpsert() => when(
    () => local.upsert(
      name: any(named: 'name'),
      state: any(named: 'state'),
      country: any(named: 'country'),
      lat: any(named: 'lat'),
      lon: any(named: 'lon'),
      searchedAt: any(named: 'searchedAt'),
      keep: any(named: 'keep'),
    ),
  );

  group('recent', () {
    test('maps the rows to entities, newest first', () async {
      when(() => local.newest(limit: any(named: 'limit')))
          .thenAnswer((_) async => [row(2, 'B', 2), row(1, 'A', 1)]);

      final result = await repository.recent(limit: 10);

      final names = switch (result) {
        Success(:final value) => [for (final r in value) r.city.name],
        Err() => <String>[],
      };
      expect(names, ['B', 'A']);
    });

    test('passes the limit to the data source', () async {
      when(() => local.newest(limit: any(named: 'limit')))
          .thenAnswer((_) async => []);

      final result = await repository.recent(limit: 3);

      expect(result, const Result<List<RecentSearch>>.success([]));
      verify(() => local.newest(limit: 3)).called(1);
    });

    test('returns CacheFailure and logs when the read fails', () async {
      when(() => local.newest(limit: any(named: 'limit')))
          .thenThrow(const CacheException());

      expect(
        await repository.recent(limit: 10),
        const Result<List<RecentSearch>>.err(Failure.cache()),
      );
      verify(() => logger.error(any(), any())).called(1);
    });
  });

  group('save', () {
    test('stamps searchedAt from the clock and passes keep', () async {
      stubUpsert().thenAnswer((_) async {});

      final result = await repository.save(pune, keep: 10);

      expect(result, const Result<void>.success(null));
      verify(
        () => local.upsert(
          name: 'Pune',
          state: 'Maharashtra',
          country: 'IN',
          lat: 18.5204,
          lon: 73.8567,
          searchedAt: clock.time,
          keep: 10,
        ),
      ).called(1);
      verifyNever(() => logger.error(any(), any()));
    });

    test('keeps a city without a state', () async {
      stubUpsert().thenAnswer((_) async {});

      await repository.save(singapore, keep: 10);

      verify(
        () => local.upsert(
          name: 'Singapore',
          country: 'SG',
          lat: singapore.lat,
          lon: singapore.lon,
          searchedAt: clock.time,
          keep: 10,
        ),
      ).called(1);
    });

    test('returns CacheFailure and logs when the write fails', () async {
      stubUpsert().thenThrow(const CacheException());

      expect(
        await repository.save(pune, keep: 10),
        const Result<void>.err(Failure.cache()),
      );
      verify(() => logger.error(any(), any())).called(1);
    });
  });

  group('clear', () {
    test('returns Success', () async {
      when(() => local.clear()).thenAnswer((_) async {});

      expect(await repository.clear(), const Result<void>.success(null));
    });

    test('returns CacheFailure when the delete fails', () async {
      when(() => local.clear()).thenThrow(const CacheException());

      expect(await repository.clear(), const Result<void>.err(Failure.cache()));
      verify(() => logger.error(any(), any())).called(1);
    });
  });
}
