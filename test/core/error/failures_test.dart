import 'package:flutter_test/flutter_test.dart';
import 'package:weather_app/core/error/failures.dart';

void main() {
  group('Failure', () {
    test('cases without fields are equal to another instance of the same '
        'case', () {
      expect(const Failure.network(), const NetworkFailure());
      expect(const Failure.network(), isNot(const Failure.unknown()));
    });

    test('ServerFailure compares by statusCode', () {
      expect(
        const Failure.server(statusCode: 500),
        const ServerFailure(statusCode: 500),
      );
      expect(
        const Failure.server(statusCode: 500),
        isNot(const Failure.server(statusCode: 503)),
      );
      expect(const ServerFailure().statusCode, isNull);
    });

    test('every case is a distinct type an exhaustive switch can name', () {
      const failures = <Failure>[
        Failure.network(),
        Failure.server(statusCode: 500),
        Failure.unauthorized(),
        Failure.notFound(),
        Failure.rateLimit(),
        Failure.cache(),
        Failure.locationPermissionDenied(),
        Failure.locationPermanentlyDenied(),
        Failure.locationServiceDisabled(),
        Failure.unknown(),
      ];

      // No default branch: a new Failure case must be added here to compile.
      final names = failures.map(
        (failure) => switch (failure) {
          NetworkFailure() => 'network',
          ServerFailure(:final statusCode) => 'server $statusCode',
          UnauthorizedFailure() => 'unauthorized',
          NotFoundFailure() => 'notFound',
          RateLimitFailure() => 'rateLimit',
          CacheFailure() => 'cache',
          LocationPermissionDeniedFailure() => 'permissionDenied',
          LocationPermanentlyDeniedFailure() => 'permanentlyDenied',
          LocationServiceDisabledFailure() => 'serviceDisabled',
          UnknownFailure() => 'unknown',
        },
      );

      expect(names.toSet(), hasLength(failures.length));
      expect(names, contains('server 500'));
    });

    test('toString names the case', () {
      expect(const Failure.notFound().toString(), contains('notFound'));
      expect(const Failure.server(statusCode: 502).toString(), contains('502'));
    });
  });
}
