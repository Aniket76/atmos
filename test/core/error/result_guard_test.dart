import 'package:flutter_test/flutter_test.dart';
import 'package:weather_app/core/error/exceptions.dart';
import 'package:weather_app/core/error/failures.dart';
import 'package:weather_app/core/error/result.dart';
import 'package:weather_app/core/error/result_guard.dart';

void main() {
  group('guardResult', () {
    test('returns Success with the value when the action completes', () async {
      final result = await guardResult(() async => 'Pune');

      expect(result, const Result.success('Pune'));
    });

    test('returns Err with the matching failure when the action throws an '
        'AppException', () async {
      final result = await guardResult<String>(
        () async => throw const NotFoundException(),
      );

      expect(result, const Result<String>.err(Failure.notFound()));
    });

    test('keeps the status code of a ServerException', () async {
      final result = await guardResult<String>(
        () async => throw const ServerException(statusCode: 502),
      );

      expect(result, const Result<String>.err(Failure.server(statusCode: 502)));
    });

    test('returns UnknownFailure when the action throws any other '
        'Exception', () async {
      final result = await guardResult<String>(
        () async => throw const FormatException('bad json'),
      );

      expect(result, const Result<String>.err(Failure.unknown()));
    });

    test('rethrows an Error, because it is a bug rather than a failure', () {
      expect(
        () => guardResult<String>(() async => throw StateError('bug')),
        throwsStateError,
      );
    });
  });

  group('failureFor', () {
    const cases = <AppException, Failure>{
      NetworkException(): Failure.network(),
      ServerException(statusCode: 500): Failure.server(statusCode: 500),
      ServerException(): Failure.server(),
      UnauthorizedException(): Failure.unauthorized(),
      NotFoundException(): Failure.notFound(),
      RateLimitException(): Failure.rateLimit(),
      CacheException(): Failure.cache(),
      LocationPermissionDeniedException(): Failure.locationPermissionDenied(),
      LocationPermanentlyDeniedException(): Failure.locationPermanentlyDenied(),
      LocationServiceDisabledException(): Failure.locationServiceDisabled(),
    };

    for (final MapEntry(key: exception, value: failure) in cases.entries) {
      test('maps $exception to $failure', () {
        expect(failureFor(exception), failure);
      });
    }
  });
}
