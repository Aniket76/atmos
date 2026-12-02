import 'package:freezed_annotation/freezed_annotation.dart';

part 'failures.freezed.dart';

/// Why an operation failed, as seen above the repository layer.
///
/// Repositories return these inside `Err`; Blocs and widgets read them with an
/// exhaustive `switch`, so adding a case is a compile error everywhere it must
/// be handled. The copy for each case lives in `AppErrorView`
/// (DESIGN.md §8.3).
@freezed
sealed class Failure with _$Failure {
  /// No connection, or the request timed out before reaching the server.
  const factory network() = NetworkFailure;

  /// The server answered with an unexpected status, or a payload we couldn't
  /// read. [statusCode] is null when the response body was the problem.
  const factory server({int? statusCode}) = ServerFailure;

  /// HTTP 401: the API key is missing or invalid.
  const factory unauthorized() = UnauthorizedFailure;

  /// HTTP 404: the requested place or resource doesn't exist.
  const factory notFound() = NotFoundFailure;

  /// HTTP 429: the free-plan quota is used up for now.
  const factory rateLimit() = RateLimitFailure;

  /// Reading from or writing to local storage failed.
  const factory cache() = CacheFailure;

  /// The user declined location access, but can still be asked again.
  const factory locationPermissionDenied() = LocationPermissionDeniedFailure;

  /// Location access is blocked until the user changes it in system settings.
  const factory locationPermanentlyDenied() = LocationPermanentlyDeniedFailure;

  /// The device's location services are switched off.
  const factory locationServiceDisabled() = LocationServiceDisabledFailure;

  /// Anything we didn't anticipate. Seeing this means a mapping is missing.
  const factory unknown() = UnknownFailure;
}
