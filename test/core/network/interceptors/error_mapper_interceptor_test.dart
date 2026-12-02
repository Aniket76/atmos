import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http_mock_adapter/http_mock_adapter.dart';
import 'package:weather_app/core/error/exceptions.dart';
import 'package:weather_app/core/network/interceptors/error_mapper_interceptor.dart';

void main() {
  const path = '/data/2.5/weather';
  final request = RequestOptions(path: path);

  DioException errorOf(DioExceptionType type) =>
      DioException(requestOptions: request, type: type);

  DioException statusError(int? statusCode) => DioException(
    requestOptions: request,
    type: DioExceptionType.badResponse,
    response: statusCode == null
        ? null
        : Response<void>(requestOptions: request, statusCode: statusCode),
  );

  group('ErrorMapperInterceptor.exceptionFor', () {
    for (final type in [
      DioExceptionType.connectionError,
      DioExceptionType.connectionTimeout,
      DioExceptionType.sendTimeout,
      DioExceptionType.receiveTimeout,
      DioExceptionType.badCertificate,
    ]) {
      test('maps ${type.name} to NetworkException', () {
        expect(
          ErrorMapperInterceptor.exceptionFor(errorOf(type)),
          isA<NetworkException>(),
        );
      });
    }

    test('maps 401 to UnauthorizedException', () {
      expect(
        ErrorMapperInterceptor.exceptionFor(statusError(401)),
        isA<UnauthorizedException>(),
      );
    });

    test('maps 404 to NotFoundException', () {
      expect(
        ErrorMapperInterceptor.exceptionFor(statusError(404)),
        isA<NotFoundException>(),
      );
    });

    test('maps 429 to RateLimitException', () {
      expect(
        ErrorMapperInterceptor.exceptionFor(statusError(429)),
        isA<RateLimitException>(),
      );
    });

    for (final status in [400, 500, 503]) {
      test('maps any other status ($status) to ServerException with that '
          'status', () {
        expect(
          ErrorMapperInterceptor.exceptionFor(statusError(status)),
          isA<ServerException>().having(
            (e) => e.statusCode,
            'statusCode',
            status,
          ),
        );
      });
    }

    test('maps a bad response without a status to ServerException with no '
        'status', () {
      expect(
        ErrorMapperInterceptor.exceptionFor(statusError(null)),
        isA<ServerException>().having((e) => e.statusCode, 'statusCode', null),
      );
    });

    for (final type in [
      DioExceptionType.unknown,
      DioExceptionType.transformTimeout,
    ]) {
      test('maps ${type.name} (an unreadable body) to ServerException', () {
        expect(
          ErrorMapperInterceptor.exceptionFor(errorOf(type)),
          isA<ServerException>().having(
            (e) => e.statusCode,
            'statusCode',
            null,
          ),
        );
      });
    }

    test('returns null for a cancelled request', () {
      expect(
        ErrorMapperInterceptor.exceptionFor(errorOf(DioExceptionType.cancel)),
        isNull,
      );
    });

    test('names the method and path, never the query string, in the log '
        'message', () {
      final withQuery = RequestOptions(
        path: path,
        queryParameters: {'appid': 'secret'},
      );

      final exception = ErrorMapperInterceptor.exceptionFor(
        DioException.connectionError(
          requestOptions: withQuery,
          reason: 'offline',
        ),
      );

      expect(exception?.message, 'GET $path');
    });
  });

  group('ErrorMapperInterceptor', () {
    late Dio dio;
    late DioAdapter adapter;

    setUp(() {
      dio = Dio(BaseOptions(baseUrl: 'https://api.example.com'))
        ..interceptors.add(const ErrorMapperInterceptor());
      adapter = DioAdapter(dio: dio, matcher: const UrlRequestMatcher());
    });

    test('puts the matching AppException in DioException.error', () async {
      adapter.onGet(path, (server) => server.reply(404, {'cod': '404'}));

      await expectLater(
        dio.get<void>(path),
        throwsA(
          isA<DioException>()
              .having((e) => e.type, 'type', DioExceptionType.badResponse)
              .having((e) => e.error, 'error', isA<NotFoundException>()),
        ),
      );
    });

    test('leaves an error that is already mapped as it is', () async {
      const mapped = RateLimitException();
      adapter.onGet(
        path,
        (server) => server.throws(
          500,
          DioException(
            requestOptions: request,
            type: DioExceptionType.badResponse,
            error: mapped,
          ),
        ),
      );

      await expectLater(
        dio.get<void>(path),
        throwsA(
          isA<DioException>().having((e) => e.error, 'error', same(mapped)),
        ),
      );
    });

    test('leaves a cancelled request unchanged', () async {
      final cancelToken = CancelToken()..cancel('disposed');

      await expectLater(
        dio.get<void>(path, cancelToken: cancelToken),
        throwsA(
          isA<DioException>()
              .having((e) => e.type, 'type', DioExceptionType.cancel)
              .having((e) => e.error, 'error', isNot(isA<AppException>())),
        ),
      );
    });
  });
}
