import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http_mock_adapter/http_mock_adapter.dart';
import 'package:talker_flutter/talker_flutter.dart';
import 'package:weather_app/core/network/interceptors/api_key_interceptor.dart';
import 'package:weather_app/core/network/interceptors/talker_log_interceptor.dart';

void main() {
  const apiKey = 'secret-key-123';
  const path = '/data/2.5/weather';

  late Talker talker;
  late Dio dio;
  late DioAdapter adapter;

  List<TalkerData> entriesWithKey(String key) =>
      talker.history.where((entry) => entry.key == key).toList();

  String allLogText() =>
      talker.history.map((entry) => entry.generateTextMessage()).join('\n');

  setUp(() {
    talker = Talker(settings: TalkerSettings(useConsoleLogs: false));
    dio = Dio(BaseOptions(baseUrl: 'https://api.example.com'))
      ..interceptors.addAll([
        const ApiKeyInterceptor(apiKey),
        TalkerLogInterceptor(talker),
      ]);
    adapter = DioAdapter(dio: dio, matcher: const UrlRequestMatcher());
  });

  group('TalkerLogInterceptor', () {
    test('logs the request and the response with the key hidden', () async {
      adapter.onGet(path, (server) => server.reply(200, {'name': 'Pune'}));

      await dio.get<void>(path, queryParameters: {'q': 'Pune'});

      final request = entriesWithKey(TalkerKey.httpRequest).single;
      final response = entriesWithKey(TalkerKey.httpResponse).single;
      expect(request.message, contains('appid=***'));
      expect(request.message, contains('q=Pune'));
      expect(response.message, contains('appid=***'));
      expect(response.generateTextMessage(), contains('Pune'));
      expect(allLogText(), isNot(contains(apiKey)));
    });

    test('logs an error with the key hidden, in the URL and in the error '
        'message', () async {
      adapter.onGet(
        path,
        (server) => server.replyCallback(0, (options) {
          throw DioException.connectionError(
            requestOptions: options,
            // Platform errors such as HttpException quote the full URL.
            reason: 'Connection closed, uri = /x?appid=$apiKey&units=metric',
          );
        }),
      );

      await expectLater(dio.get<void>(path), throwsA(isA<DioException>()));

      final error = entriesWithKey(TalkerKey.httpError).single;
      final text = error.generateTextMessage();
      expect(error.logLevel, LogLevel.error);
      expect(error.message, contains('appid=***'));
      expect(text, contains('uri = /x?appid=***&units=metric'));
      expect(allLogText(), isNot(contains(apiKey)));
    });

    test('logs an error without a message', () async {
      adapter.onGet(
        path,
        (server) => server.replyCallback(0, (options) {
          throw DioException(requestOptions: options);
        }),
      );

      await expectLater(dio.get<void>(path), throwsA(isA<DioException>()));

      expect(entriesWithKey(TalkerKey.httpError), hasLength(1));
    });

    test('logs the error of each new request, even when it reuses the same '
        'RequestOptions', () async {
      adapter.onGet(path, (server) => server.reply(500, {'cod': 500}));
      final options = RequestOptions(baseUrl: dio.options.baseUrl, path: path);

      for (var i = 0; i < 2; i++) {
        await expectLater(
          dio.fetch<void>(options),
          throwsA(isA<DioException>()),
        );
      }

      expect(entriesWithKey(TalkerKey.httpError), hasLength(2));
    });
  });
}
