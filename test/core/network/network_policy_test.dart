import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:weather_app/core/network/network_policy.dart';

void main() {
  final request = RequestOptions(path: '/data/2.5/weather');

  DioException errorOf(DioExceptionType type) =>
      DioException(requestOptions: request, type: type);

  DioException statusError(int? statusCode) => DioException(
    requestOptions: request,
    type: DioExceptionType.badResponse,
    response: statusCode == null
        ? null
        : Response<void>(requestOptions: request, statusCode: statusCode),
  );

  group('NetworkPolicy', () {
    test('times out after 10 seconds and retries twice after 1 s and 3 s', () {
      expect(NetworkPolicy.timeout, const Duration(seconds: 10));
      expect(NetworkPolicy.retries, 2);
      expect(NetworkPolicy.retryDelays, const [
        Duration(seconds: 1),
        Duration(seconds: 3),
      ]);
    });

    group('shouldRetry', () {
      for (final type in [
        DioExceptionType.connectionError,
        DioExceptionType.connectionTimeout,
        DioExceptionType.sendTimeout,
        DioExceptionType.receiveTimeout,
      ]) {
        test('retries a ${type.name}', () {
          expect(NetworkPolicy.shouldRetry(errorOf(type), 1), isTrue);
        });
      }

      for (final type in [
        DioExceptionType.cancel,
        DioExceptionType.badCertificate,
        DioExceptionType.unknown,
        DioExceptionType.transformTimeout,
      ]) {
        test('does not retry a ${type.name}', () {
          expect(NetworkPolicy.shouldRetry(errorOf(type), 1), isFalse);
        });
      }

      for (final status in [500, 502, 503, 504, 599]) {
        test('retries a $status response', () {
          expect(NetworkPolicy.shouldRetry(statusError(status), 1), isTrue);
        });
      }

      for (final status in [400, 401, 404, 408, 429, 600]) {
        test('does not retry a $status response', () {
          expect(NetworkPolicy.shouldRetry(statusError(status), 1), isFalse);
        });
      }

      test('does not retry a bad response without a status code', () {
        expect(NetworkPolicy.shouldRetry(statusError(null), 1), isFalse);
      });
    });
  });
}
