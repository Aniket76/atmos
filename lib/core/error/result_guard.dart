import 'package:weather_app/core/error/exceptions.dart';
import 'package:weather_app/core/error/failures.dart';
import 'package:weather_app/core/error/result.dart';

/// Runs [action] and turns its outcome into a [Result].
///
/// Repository implementations wrap every data-source call in this, so the
/// exception → failure mapping lives in one place:
///
/// ```dart
/// @override
/// Future<Result<City>> cityAt(double lat, double lon) =>
///     guardResult(() async => _remote.reverse(lat, lon).toEntity());
/// ```
///
/// An [AppException] becomes its matching [Failure]. Any other [Exception]
/// becomes [UnknownFailure]. An [Error] is a bug, not an expected failure, so
/// it is rethrown for the global error handler to report.
Future<Result<T>> guardResult<T>(Future<T> Function() action) async {
  try {
    return Result<T>.success(await action());
  } on AppException catch (e) {
    return Result<T>.err(failureFor(e));
  } on Exception {
    // Explicit <T>: a bare `const Result.err(...)` infers Result<Never>, which
    // doesn't equal Result<T> and breaks Bloc state comparisons.
    return Result<T>.err(const Failure.unknown());
  }
}

/// The [Failure] that matches [exception].
Failure failureFor(AppException exception) => switch (exception) {
  NetworkException() => const Failure.network(),
  ServerException(:final statusCode) => Failure.server(statusCode: statusCode),
  UnauthorizedException() => const Failure.unauthorized(),
  NotFoundException() => const Failure.notFound(),
  RateLimitException() => const Failure.rateLimit(),
  CacheException() => const Failure.cache(),
  LocationPermissionDeniedException() =>
    const Failure.locationPermissionDenied(),
  LocationPermanentlyDeniedException() =>
    const Failure.locationPermanentlyDenied(),
  LocationServiceDisabledException() => const Failure.locationServiceDisabled(),
};
