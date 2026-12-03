import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:json_annotation/json_annotation.dart';
import 'package:weather_app/core/error/exceptions.dart';
import 'package:weather_app/core/network/guard_request.dart';

void main() {
  final request = RequestOptions(path: '/data/2.5/weather');

  group('guardRequest', () {
    test('returns the value when the request succeeds', () async {
      expect(await guardRequest(() async => 'Pune'), 'Pune');
    });

    test('throws the AppException that ErrorMapperInterceptor put in the '
        'DioException', () async {
      const mapped = NotFoundException('GET /data/2.5/weather');

      await expectLater(
        guardRequest<String>(
          () async => throw DioException(
            requestOptions: request,
            type: DioExceptionType.badResponse,
            error: mapped,
          ),
        ),
        throwsA(same(mapped)),
      );
    });

    test('throws a ServerException for a DioException with no mapped error, '
        'such as a cancelled request', () async {
      await expectLater(
        guardRequest<String>(
          () async => throw DioException.requestCancelled(
            requestOptions: request,
            reason: 'disposed',
          ),
        ),
        throwsA(
          isA<ServerException>()
              .having((e) => e.statusCode, 'statusCode', isNull)
              .having((e) => e.message, 'message', contains('cancel')),
        ),
      );
    });

    test('turns an unreadable payload into a ServerException with no status '
        'code', () async {
      await expectLater(
        guardRequest<String>(
          () async => throw CheckedFromJsonException(
            <String, Object?>{},
            'main',
            'CurrentWeatherDto',
            'missing',
          ),
        ),
        throwsA(
          isA<ServerException>()
              .having((e) => e.statusCode, 'statusCode', isNull)
              .having((e) => e.message, 'message', contains('main')),
        ),
      );
    });

    test('keeps the stack trace of the original failure', () async {
      final original = StackTrace.current;

      try {
        await guardRequest<String>(
          () async => Error.throwWithStackTrace(
            DioException(
              requestOptions: request,
              error: const NetworkException(),
            ),
            original,
          ),
        );
        fail('guardRequest should have thrown');
      } on NetworkException catch (_, stackTrace) {
        expect(stackTrace.toString(), original.toString());
      }
    });

    test('lets anything other than a DioException through unchanged', () {
      expect(
        () => guardRequest<String>(() async => throw const FormatException()),
        throwsFormatException,
      );
    });
  });
}
