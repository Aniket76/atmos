import 'dart:convert';
import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http_mock_adapter/http_mock_adapter.dart'
    show DioAdapter, UrlRequestMatcher;
import 'package:talker_flutter/talker_flutter.dart';
import 'package:weather_app/core/config/app_config.dart';
import 'package:weather_app/core/config/flavor.dart';
import 'package:weather_app/core/error/exceptions.dart';
import 'package:weather_app/core/monitoring/app_logger.dart';
import 'package:weather_app/core/network/dio_factory.dart';
import 'package:weather_app/features/weather/data/datasources/weather_api.dart';
import 'package:weather_app/features/weather/data/datasources/weather_remote_data_source.dart';

/// Runs the real Dio and interceptor chain against http_mock_adapter.
void main() {
  const apiKey = 'secret-key-123';
  const currentPath = '/data/2.5/weather';
  const forecastPath = '/data/2.5/forecast';
  const airPath = '/data/2.5/air_pollution';

  late DioAdapter adapter;
  late WeatherRemoteDataSource dataSource;

  Map<String, Object?> fixture(String name) =>
      jsonDecode(File('test/fixtures/$name.json').readAsStringSync())
          as Map<String, Object?>;

  setUp(() {
    final dio = createDio(
      config: AppConfig.create(
        flavor: Flavor.dev,
        openWeatherApiKey: apiKey,
        openWeatherBaseUrl: 'https://api.example.com',
      ),
      logger: AppLogger(
        Talker(settings: TalkerSettings(useConsoleLogs: false)),
      ),
      retryDelays: const [],
    );
    adapter = DioAdapter(dio: dio, matcher: const UrlRequestMatcher());
    dataSource = WeatherRemoteDataSource(WeatherApi(dio));
  });

  /// Answers [path] with [body] and records the request's query parameters.
  Map<String, dynamic> capture(String path, Map<String, Object?> body) {
    final query = <String, dynamic>{};
    adapter.onGet(
      path,
      (server) => server.replyCallback(200, (options) {
        query.addAll(options.queryParameters);
        return body;
      }),
    );
    return query;
  }

  group('requests', () {
    final expected = {
      'lat': 18.5204,
      'lon': 73.8567,
      'appid': apiKey,
      'units': 'metric',
    };

    test('GET /data/2.5/weather with lat, lon, appid and units=metric, and '
        'no lang', () async {
      final query = capture(currentPath, fixture('current_weather'));

      final dto = await dataSource.current(18.5204, 73.8567);

      expect(query, expected);
      expect(dto.name, 'Pune');
    });

    test('GET /data/2.5/forecast with lat, lon, appid and units=metric, and '
        'no lang', () async {
      final query = capture(forecastPath, fixture('forecast'));

      final dto = await dataSource.forecast(18.5204, 73.8567);

      expect(query, expected);
      expect(dto.items, hasLength(8));
    });

    test('GET /data/2.5/air_pollution with lat, lon, appid and '
        'units=metric, and no lang', () async {
      final query = capture(airPath, fixture('air_pollution'));

      final dto = await dataSource.airPollution(18.5204, 73.8567);

      expect(query, expected);
      expect(dto.items.single.main.aqi, 3);
    });
  });

  group('errors', () {
    void replyWith(int status) => adapter.onGet(
      currentPath,
      (server) => server.reply(status, {'cod': status}),
    );

    for (final (status, name, matcher) in [
      (401, 'UnauthorizedException', isA<UnauthorizedException>()),
      (404, 'NotFoundException', isA<NotFoundException>()),
      (429, 'RateLimitException', isA<RateLimitException>()),
      (
        500,
        'ServerException',
        isA<ServerException>().having((e) => e.statusCode, 'status', 500),
      ),
    ]) {
      test('throws $name for $status', () async {
        replyWith(status);

        await expectLater(dataSource.current(18.52, 73.86), throwsA(matcher));
      });
    }

    test('throws NetworkException for a connection error', () async {
      adapter.onGet(
        currentPath,
        (server) => server.throws(
          0,
          DioException(
            requestOptions: RequestOptions(path: currentPath),
            type: DioExceptionType.connectionError,
          ),
        ),
      );

      await expectLater(
        dataSource.current(18.52, 73.86),
        throwsA(isA<NetworkException>()),
      );
    });

    test('throws ServerException for an unreadable body', () async {
      adapter.onGet(currentPath, (server) => server.reply(200, {'cod': 200}));

      await expectLater(
        dataSource.current(18.52, 73.86),
        throwsA(
          isA<ServerException>().having((e) => e.statusCode, 'status', isNull),
        ),
      );
    });
  });
}
