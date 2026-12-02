import 'package:flutter_test/flutter_test.dart';
import 'package:weather_app/core/error/exceptions.dart';

void main() {
  group('AppException', () {
    const exceptions = <AppException, String>{
      NetworkException(): 'NetworkException',
      UnauthorizedException(): 'UnauthorizedException',
      NotFoundException(): 'NotFoundException',
      RateLimitException(): 'RateLimitException',
      CacheException(): 'CacheException',
      LocationPermissionDeniedException(): 'LocationPermissionDeniedException',
      LocationPermanentlyDeniedException():
          'LocationPermanentlyDeniedException',
      LocationServiceDisabledException(): 'LocationServiceDisabledException',
    };

    test('is an Exception, so callers can catch it as one', () {
      expect(const NetworkException(), isA<Exception>());
    });

    for (final MapEntry(key: exception, value: name) in exceptions.entries) {
      test('$name.toString is its name without a message', () {
        expect(exception.toString(), name);
        expect(exception.message, isNull);
      });
    }

    test('toString appends the log message when one is given', () {
      expect(
        const CacheException('decode failed').toString(),
        'CacheException: decode failed',
      );
      expect(
        const LocationServiceDisabledException('gps off').toString(),
        'LocationServiceDisabledException: gps off',
      );
    });
  });

  group('ServerException', () {
    test('keeps the status code and message', () {
      const exception = ServerException(statusCode: 503, message: 'busy');

      expect(exception.statusCode, 503);
      expect(exception.message, 'busy');
      expect(exception.toString(), 'ServerException(statusCode: 503, busy)');
    });

    test('allows a null status code for unreadable payloads', () {
      const exception = ServerException();

      expect(exception.statusCode, isNull);
      expect(exception.toString(), 'ServerException(statusCode: null)');
    });
  });
}
