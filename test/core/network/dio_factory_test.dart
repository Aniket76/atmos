import 'package:dio/dio.dart';
import 'package:dio_smart_retry/dio_smart_retry.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http_mock_adapter/http_mock_adapter.dart'
    show DioAdapter, UrlRequestMatcher;
import 'package:talker_flutter/talker_flutter.dart';
import 'package:weather_app/core/config/app_config.dart';
import 'package:weather_app/core/config/flavor.dart';
import 'package:weather_app/core/error/exceptions.dart';
import 'package:weather_app/core/monitoring/app_logger.dart';
import 'package:weather_app/core/network/dio_factory.dart';
import 'package:weather_app/core/network/interceptors/api_key_interceptor.dart';
import 'package:weather_app/core/network/interceptors/error_mapper_interceptor.dart';
import 'package:weather_app/core/network/interceptors/talker_log_interceptor.dart';
import 'package:weather_app/core/network/network_policy.dart';

/// Tests the real chain that `createDio` builds, with http_mock_adapter in
/// place of the network. Retry delays are zero so the tests stay fast.
void main() {
  const apiKey = 'secret-key-123';
  const baseUrl = 'https://api.example.com';
  const path = '/data/2.5/weather';

  final config = AppConfig.create(
    flavor: Flavor.dev,
    openWeatherApiKey: apiKey,
    openWeatherBaseUrl: baseUrl,
  );

  late Talker talker;
  late Dio dio;
  late DioAdapter adapter;
  late int attempts;

  setUp(() {
    talker = Talker(settings: TalkerSettings(useConsoleLogs: false));
    dio = createDio(
      config: config,
      logger: AppLogger(talker),
      retryDelays: const [],
    );
    adapter = DioAdapter(dio: dio, matcher: const UrlRequestMatcher());
    attempts = 0;
  });

  /// Every attempt answers with [status].
  void replyWith(int status) => adapter.onGet(
    path,
    (server) => server.replyCallback(status, (_) {
      attempts++;
      return {'cod': status};
    }),
  );

  /// Every attempt fails before a response with an error of [type].
  void failWith(DioExceptionType type, {String reason = 'offline'}) =>
      adapter.onGet(
        path,
        (server) => server.replyCallback(0, (options) {
          attempts++;
          throw DioException(
            requestOptions: options,
            type: type,
            message: reason,
          );
        }),
      );

  Matcher dioErrorWith(Matcher error) =>
      isA<DioException>().having((e) => e.error, 'error', error);

  int entriesWithKey(String key) =>
      talker.history.where((entry) => entry.key == key).length;

  group('createDio', () {
    test('uses the configured base URL and 10 s timeouts', () {
      expect(dio.options.baseUrl, baseUrl);
      expect(dio.options.connectTimeout, NetworkPolicy.timeout);
      expect(dio.options.receiveTimeout, NetworkPolicy.timeout);
    });

    test('adds the interceptors in the fixed order: ApiKey, Retry, Talker '
        'logger, ErrorMapper', () {
      // Dio puts its own ImplyContentTypeInterceptor first.
      final types = dio.interceptors.map((i) => i.runtimeType).toList();

      expect(types.sublist(types.indexOf(ApiKeyInterceptor)), [
        ApiKeyInterceptor,
        RetryInterceptor,
        TalkerLogInterceptor,
        ErrorMapperInterceptor,
      ]);
    });

    test('retries twice, after the policy delays, by default', () {
      final appDio = createDio(config: config, logger: AppLogger(talker));

      final retry = appDio.interceptors.whereType<RetryInterceptor>().single;
      expect(retry.retries, NetworkPolicy.retries);
      expect(retry.retryDelays, NetworkPolicy.retryDelays);
    });
  });

  group('request', () {
    test('carries appid and metric units, and never lang', () async {
      replyWith(200);

      final response = await dio.get<void>(
        path,
        queryParameters: {'q': 'Pune', 'lang': 'hi'},
      );

      expect(response.requestOptions.queryParameters, {
        'q': 'Pune',
        'appid': apiKey,
        'units': 'metric',
      });
      expect(attempts, 1);
    });
  });

  group('errors', () {
    for (final (status, matcher) in [
      (401, isA<UnauthorizedException>()),
      (404, isA<NotFoundException>()),
      (429, isA<RateLimitException>()),
      (400, isA<ServerException>().having((e) => e.statusCode, 'status', 400)),
    ]) {
      test('a $status maps to its AppException without a retry', () async {
        replyWith(status);

        await expectLater(dio.get<void>(path), throwsA(dioErrorWith(matcher)));
        expect(attempts, 1);
      });
    }

    test('a 5xx is retried twice, then maps to ServerException', () async {
      replyWith(503);

      await expectLater(
        dio.get<void>(path),
        throwsA(
          dioErrorWith(
            isA<ServerException>().having((e) => e.statusCode, 'status', 503),
          ),
        ),
      );
      expect(attempts, 3);
    });

    for (final type in [
      DioExceptionType.connectionError,
      DioExceptionType.receiveTimeout,
    ]) {
      test(
        'a ${type.name} is retried twice, then maps to NetworkException',
        () async {
          failWith(type);

          await expectLater(
            dio.get<void>(path),
            throwsA(dioErrorWith(isA<NetworkException>())),
          );
          expect(attempts, 3);
        },
      );
    }

    test('a request that succeeds on a retry returns the response', () async {
      adapter.onGet(
        path,
        (server) => server.replyCallback(200, (options) {
          attempts++;
          if (attempts == 1) {
            throw DioException.connectionError(
              requestOptions: options,
              reason: 'offline',
            );
          }
          return {'name': 'Pune'};
        }),
      );

      final response = await dio.get<Map<String, dynamic>>(path);

      expect(response.data, {'name': 'Pune'});
      expect(attempts, 2);
    });
  });

  group('logging', () {
    test('logs every attempt and the final error once', () async {
      replyWith(503);

      await expectLater(dio.get<void>(path), throwsA(isA<DioException>()));

      expect(entriesWithKey(TalkerKey.httpRequest), 3);
      expect(entriesWithKey(TalkerKey.httpError), 1);
      // One warning from the retry interceptor per retry.
      expect(entriesWithKey(TalkerKey.warning), 2);
    });

    test('never writes the API key, even when an error quotes the full '
        'URL', () async {
      replyWith(200);
      await dio.get<void>(path, queryParameters: {'q': 'Pune'});
      adapter.reset();
      failWith(
        DioExceptionType.connectionError,
        reason: 'Connection closed, uri = $baseUrl$path?appid=$apiKey',
      );
      await expectLater(dio.get<void>(path), throwsA(isA<DioException>()));

      final everything = talker.history
          .map((entry) => entry.generateTextMessage())
          .join('\n');
      expect(everything, contains('appid=***'));
      expect(everything, isNot(contains(apiKey)));
    });
  });
}
