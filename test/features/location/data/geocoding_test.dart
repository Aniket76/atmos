import 'dart:convert';
import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http_mock_adapter/http_mock_adapter.dart'
    show DioAdapter, UrlRequestMatcher;
import 'package:mocktail/mocktail.dart';
import 'package:talker_flutter/talker_flutter.dart';
import 'package:weather_app/core/config/app_config.dart';
import 'package:weather_app/core/config/flavor.dart';
import 'package:weather_app/core/error/exceptions.dart';
import 'package:weather_app/core/error/failures.dart';
import 'package:weather_app/core/error/result.dart';
import 'package:weather_app/core/location/coordinates.dart';
import 'package:weather_app/core/monitoring/app_logger.dart';
import 'package:weather_app/core/network/dio_factory.dart';
import 'package:weather_app/features/location/data/datasources/geocoding_api.dart';
import 'package:weather_app/features/location/data/datasources/geocoding_remote_data_source.dart';
import 'package:weather_app/features/location/data/mappers/city_mapper.dart';
import 'package:weather_app/features/location/data/models/city_dto.dart';
import 'package:weather_app/features/location/data/repositories/geocoding_repository_impl.dart';
import 'package:weather_app/features/location/domain/entities/city.dart';

import '../../../helpers/weather_fixtures.dart';

class _MockRemote extends Mock implements GeocodingRemoteDataSource;

List<Object?> fixture(String name) =>
    jsonDecode(File('test/fixtures/$name.json').readAsStringSync())
        as List<Object?>;

void main() {
  const path = '/geo/1.0/reverse';
  const coordinates = Coordinates(lat: 18.5204, lon: 73.8567);

  group('CityDto and mapper', () {
    test('reads a place with a state', () {
      final dto = CityDto.fromJson(
        fixture('reverse_geocoding').first! as Map<String, Object?>,
      );

      expect(dto.toEntity(), pune);
    });

    test('reads a place without a state', () {
      final dto = CityDto.fromJson(
        fixture('reverse_geocoding_no_state').first! as Map<String, Object?>,
      );

      expect(dto.state, isNull);
      expect(dto.toEntity().name, 'Singapore');
    });
  });

  group('GeocodingRemoteDataSource', () {
    late DioAdapter adapter;
    late GeocodingRemoteDataSource dataSource;

    setUp(() {
      final dio = createDio(
        config: AppConfig.create(
          flavor: Flavor.dev,
          openWeatherApiKey: 'key',
          openWeatherBaseUrl: 'https://api.example.com',
        ),
        logger: AppLogger(
          Talker(settings: TalkerSettings(useConsoleLogs: false)),
        ),
        retryDelays: const [],
      );
      adapter = DioAdapter(dio: dio, matcher: const UrlRequestMatcher());
      dataSource = GeocodingRemoteDataSource(GeocodingApi(dio));
    });

    test('requests /geo/1.0/reverse with lat, lon, limit=1, appid and no '
        'lang', () async {
      final query = <String, dynamic>{};
      adapter.onGet(
        path,
        (s) => s.replyCallback(200, (o) {
          query.addAll(o.queryParameters);
          return fixture('reverse_geocoding');
        }),
      );

      await dataSource.cityAt(18.5204, 73.8567);

      expect(query, {
        'lat': 18.5204,
        'lon': 73.8567,
        'limit': 1,
        'appid': 'key',
        'units': 'metric',
      });
    });

    test('returns the first place', () async {
      adapter.onGet(path, (s) => s.reply(200, fixture('reverse_geocoding')));

      expect((await dataSource.cityAt(1, 2)).name, 'Pune');
    });

    test('throws NotFoundException for an empty list', () async {
      adapter.onGet(
        path,
        (s) => s.reply(200, fixture('reverse_geocoding_empty')),
      );

      await expectLater(
        dataSource.cityAt(1, 2),
        throwsA(isA<NotFoundException>()),
      );
    });

    test('throws UnauthorizedException for 401', () async {
      adapter.onGet(path, (s) => s.reply(401, {'cod': 401}));

      await expectLater(
        dataSource.cityAt(1, 2),
        throwsA(isA<UnauthorizedException>()),
      );
    });

    test('throws NetworkException for a connection error', () async {
      adapter.onGet(
        path,
        (s) => s.throws(
          0,
          DioException(
            requestOptions: RequestOptions(path: path),
            type: DioExceptionType.connectionError,
          ),
        ),
      );

      await expectLater(
        dataSource.cityAt(1, 2),
        throwsA(isA<NetworkException>()),
      );
    });
  });

  group('GeocodingRepositoryImpl', () {
    late _MockRemote remote;
    late GeocodingRepositoryImpl repository;

    setUp(() {
      remote = _MockRemote();
      repository = GeocodingRepositoryImpl(remote);
    });

    test('returns the city', () async {
      when(() => remote.cityAt(18.5204, 73.8567)).thenAnswer(
        (_) async => const CityDto(
          name: 'Pune',
          state: 'Maharashtra',
          country: 'IN',
          lat: 18.5204,
          lon: 73.8567,
        ),
      );

      expect(
        await repository.cityAt(coordinates),
        const Result<City>.success(pune),
      );
    });

    test('returns NotFoundFailure when geocoding finds nothing', () async {
      when(() => remote.cityAt(any(), any()))
          .thenThrow(const NotFoundException());

      expect(
        await repository.cityAt(coordinates),
        const Result<City>.err(Failure.notFound()),
      );
    });

    test('returns NetworkFailure offline', () async {
      when(() => remote.cityAt(any(), any()))
          .thenThrow(const NetworkException());

      expect(
        await repository.cityAt(coordinates),
        const Result<City>.err(Failure.network()),
      );
    });
  });
}
