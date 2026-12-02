import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http_mock_adapter/http_mock_adapter.dart';
import 'package:weather_app/core/network/interceptors/api_key_interceptor.dart';

void main() {
  const path = '/data/2.5/weather';

  late Dio dio;

  setUp(() {
    dio = Dio(BaseOptions(baseUrl: 'https://api.example.com'))
      ..interceptors.add(const ApiKeyInterceptor('test-key'));
    DioAdapter(
      dio: dio,
      matcher: const UrlRequestMatcher(),
    ).onGet(path, (server) => server.reply(200, <String, Object>{}));
  });

  group('ApiKeyInterceptor', () {
    test('adds the API key as appid and asks for metric units (D2)', () async {
      final response = await dio.get<void>(
        path,
        queryParameters: {'q': 'Pune'},
      );

      expect(response.requestOptions.queryParameters, {
        'q': 'Pune',
        'appid': 'test-key',
        'units': 'metric',
      });
    });

    test('replaces any units a caller asks for, because conversion happens '
        'in the UI', () async {
      final response = await dio.get<void>(
        path,
        queryParameters: {'units': 'imperial'},
      );

      expect(response.requestOptions.queryParameters['units'], 'metric');
    });

    test('never sends lang, even when a caller adds it (D3)', () async {
      final response = await dio.get<void>(
        path,
        queryParameters: {'lang': 'hi'},
      );

      expect(response.requestOptions.queryParameters, isNot(contains('lang')));
      expect(response.requestOptions.uri.query, isNot(contains('lang')));
    });

    test('works when the caller passed an unmodifiable query map', () {
      final options = RequestOptions(
        path: path,
        queryParameters: const {'q': 'Pune'},
      );

      const ApiKeyInterceptor('test-key')
          .onRequest(options, RequestInterceptorHandler());

      expect(options.queryParameters, {
        'q': 'Pune',
        'appid': 'test-key',
        'units': 'metric',
      });
    });
  });
}
