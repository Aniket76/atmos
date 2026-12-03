import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:weather_app/core/error/exceptions.dart';
import 'package:weather_app/core/error/failures.dart';
import 'package:weather_app/core/error/result.dart';
import 'package:weather_app/core/location/coordinates.dart';
import 'package:weather_app/core/monitoring/app_logger.dart';
import 'package:weather_app/core/storage/database/app_database.dart';
import 'package:weather_app/features/weather/data/datasources/weather_local_data_source.dart';
import 'package:weather_app/features/weather/data/datasources/weather_remote_data_source.dart';
import 'package:weather_app/features/weather/data/models/air_pollution_dto.dart';
import 'package:weather_app/features/weather/data/models/current_weather_dto.dart';
import 'package:weather_app/features/weather/data/models/forecast_response_dto.dart';
import 'package:weather_app/features/weather/data/repositories/weather_repository_impl.dart';
import 'package:weather_app/features/weather/domain/entities/weather_snapshot.dart';

import '../../../../helpers/fake_clock.dart';
import '../../../../helpers/weather_fixtures.dart';

class _MockRemote extends Mock implements WeatherRemoteDataSource;

class _MockLocal extends Mock implements WeatherLocalDataSource;

class _MockLogger extends Mock implements AppLogger;

Map<String, Object?> fixture(String name) =>
    jsonDecode(File('test/fixtures/$name.json').readAsStringSync())
        as Map<String, Object?>;

void main() {
  final now = DateTime.utc(2026, 12, 3, 6);
  final current = CurrentWeatherDto.fromJson(fixture('current_weather'));
  final forecast = ForecastResponseDto.fromJson(fixture('forecast'));
  final air = AirPollutionDto.fromJson(fixture('air_pollution'));
  late _MockRemote remote;
  late _MockLocal local;
  late _MockLogger logger;
  late WeatherRepositoryImpl repository;

  setUp(() {
    remote = _MockRemote();
    local = _MockLocal();
    logger = _MockLogger();
    repository = WeatherRepositoryImpl(remote, local, FakeClock(now), logger);
    when(
      () => local.write(
        key: any(named: 'key'),
        cityJson: any(named: 'cityJson'),
        payloadJson: any(named: 'payloadJson'),
        fetchedAt: any(named: 'fetchedAt'),
      ),
    ).thenAnswer((_) async {});
  });

  void remoteOk({AirPollutionDto? airResult}) {
    when(() => remote.current(any(), any())).thenAnswer((_) async => current);
    when(() => remote.forecast(any(), any())).thenAnswer((_) async => forecast);
    if (airResult == null) {
      when(() => remote.airPollution(any(), any()))
          .thenThrow(const NetworkException());
    } else {
      when(() => remote.airPollution(any(), any()))
          .thenAnswer((_) async => airResult);
    }
  }

  CachedWeatherRow row({String? city, String? payload}) => CachedWeatherRow(
    cacheKey: '18.52,73.86',
    cityJson:
        city ??
        jsonEncode({'name': 'Pune', 'country': 'IN', 'lat': 1.0, 'lon': 2.0}),
    payloadJson: payload ?? '{}',
    fetchedAt: now,
  );

  group('getCached', () {
    const where = Coordinates(lat: 18.5204, lon: 73.8567);

    test('returns null on a cache miss', () async {
      when(() => local.read(any())).thenAnswer((_) async => null);

      expect(
        await repository.getCached(where),
        const Result<WeatherSnapshot?>.success(null),
      );
      verify(() => local.read('18.52,73.86')).called(1);
    });

    test('returns the decoded snapshot with the row fetchedAt', () async {
      final payload = jsonEncode({
        'current': fixture('current_weather'),
        'forecast': fixture('forecast'),
      });
      when(() => local.read(any()))
          .thenAnswer((_) async => row(payload: payload));

      final result = await repository.getCached(where);

      final snapshot = (result as Success<WeatherSnapshot?>).value!;
      expect(snapshot.fetchedAt, now);
      expect(snapshot.forecast, hasLength(8));
      expect(snapshot.city.name, 'Pune');
    });

    for (final (label, r) in [
      ('a row that is not JSON', row(payload: 'nope')),
      ('a payload missing fields', row()),
      ('a payload that is not an object', row(payload: '[]')),
    ]) {
      test('returns CacheFailure for $label', () async {
        when(() => local.read(any())).thenAnswer((_) async => r);

        expect(
          await repository.getCached(where),
          const Result<WeatherSnapshot?>.err(Failure.cache()),
        );
      });
    }

    test('returns CacheFailure when the read throws', () async {
      when(() => local.read(any())).thenThrow(const CacheException('x'));

      expect(
        await repository.getCached(where),
        const Result<WeatherSnapshot?>.err(Failure.cache()),
      );
    });
  });

  group('fetch', () {
    test('returns the snapshot and writes the row with clock.now()', () async {
      remoteOk(airResult: air);

      final result = await repository.fetch(pune);

      final snapshot = (result as Success<WeatherSnapshot>).value;
      expect(snapshot.fetchedAt, now);
      expect(snapshot.airQuality?.aqi, 3);
      verify(() => remote.current(pune.lat, pune.lon)).called(1);
      verify(
        () => local.write(
          key: '18.52,73.86',
          cityJson: any(named: 'cityJson', that: contains('18.5204')),
          payloadJson: any(named: 'payloadJson'),
          fetchedAt: now,
        ),
      ).called(1);
    });

    test(
      'returns null air quality and warns when air pollution fails',
      () async {
        remoteOk();

        final result = await repository.fetch(pune);

        expect((result as Success<WeatherSnapshot>).value.airQuality, isNull);
        verify(() => logger.warning(any())).called(1);
      },
    );

    test(
      'returns the current failure when current and forecast both fail',
      () async {
        when(() => remote.current(any(), any()))
            .thenAnswer((_) async => throw const UnauthorizedException());
        when(
          () => remote.forecast(any(), any()),
        ).thenAnswer((_) async => throw const ServerException(statusCode: 500));
        when(() => remote.airPollution(any(), any()))
            .thenAnswer((_) async => air);

        expect(
          await repository.fetch(pune),
          const Result<WeatherSnapshot>.err(Failure.unauthorized()),
        );
      },
    );

    test('returns the forecast failure when only the forecast fails', () async {
      when(() => remote.current(any(), any())).thenAnswer((_) async => current);
      when(() => remote.forecast(any(), any()))
          .thenAnswer((_) async => throw const RateLimitException());
      when(() => remote.airPollution(any(), any()))
          .thenAnswer((_) async => air);

      expect(
        await repository.fetch(pune),
        const Result<WeatherSnapshot>.err(Failure.rateLimit()),
      );
    });

    test('warns and clamps an air quality index outside 1-5', () async {
      final json = fixture('air_pollution');
      ((json['list']! as List).first as Map<String, Object?>)['main'] = {
        'aqi': 9,
      };
      remoteOk(airResult: AirPollutionDto.fromJson(json));

      final result = await repository.fetch(pune);

      expect((result as Success<WeatherSnapshot>).value.airQuality?.aqi, 5);
      verify(() => logger.warning(any(that: contains('outside 1-5'))))
          .called(1);
    });

    test('still succeeds and warns when the cache write fails', () async {
      remoteOk(airResult: air);
      when(
        () => local.write(
          key: any(named: 'key'),
          cityJson: any(named: 'cityJson'),
          payloadJson: any(named: 'payloadJson'),
          fetchedAt: any(named: 'fetchedAt'),
        ),
      ).thenThrow(const CacheException('disk'));

      expect(await repository.fetch(pune), isA<Success<WeatherSnapshot>>());
      verify(() => logger.warning(any(that: contains('cache')))).called(1);
    });
  });

  group('clearCache', () {
    test('returns Success when the data source clears', () async {
      when(local.clear).thenAnswer((_) async {});

      expect(await repository.clearCache(), const Result<void>.success(null));
      verify(local.clear).called(1);
    });

    test('returns Err(CacheFailure) on a CacheException', () async {
      when(local.clear).thenThrow(const CacheException('disk'));

      expect(
        await repository.clearCache(),
        const Result<void>.err(Failure.cache()),
      );
    });
  });
}
