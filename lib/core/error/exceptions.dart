/// Typed exceptions thrown by data sources and device services.
///
/// They never leave the data layer: repositories catch them and return a
/// matching `Failure` (see `guardResult`). Each one maps to exactly one
/// failure, and the `switch` that does the mapping is exhaustive.
sealed class AppException implements Exception {
  const new([this.message]);

  /// Detail for logs only. Never shown to the user and never contains secrets
  /// such as the API key.
  final String? message;

  // Named explicitly: `runtimeType` is minified in release builds, and these
  // strings end up in logs and crash reports.
  String get _name => switch (this) {
    NetworkException() => 'NetworkException',
    ServerException() => 'ServerException',
    UnauthorizedException() => 'UnauthorizedException',
    NotFoundException() => 'NotFoundException',
    RateLimitException() => 'RateLimitException',
    CacheException() => 'CacheException',
    LocationPermissionDeniedException() => 'LocationPermissionDeniedException',
    LocationPermanentlyDeniedException() =>
      'LocationPermanentlyDeniedException',
    LocationServiceDisabledException() => 'LocationServiceDisabledException',
  };

  @override
  String toString() => message == null ? _name : '$_name: $message';
}

/// No connection, or the request timed out.
final class NetworkException extends AppException {
  /// Creates a [NetworkException] with an optional log [message].
  const new([super.message]);
}

/// An unexpected status code or a payload that couldn't be parsed.
final class ServerException extends AppException {
  /// Creates a [ServerException]. Leave [statusCode] null when the response
  /// body, not the status, was the problem.
  const new({this.statusCode, String? message}) : super(message);

  /// The HTTP status, if the server sent one.
  final int? statusCode;

  @override
  String toString() =>
      'ServerException(statusCode: $statusCode'
      '${message == null ? '' : ', $message'})';
}

/// HTTP 401.
final class UnauthorizedException extends AppException {
  /// Creates an [UnauthorizedException] with an optional log [message].
  const new([super.message]);
}

/// HTTP 404.
final class NotFoundException extends AppException {
  /// Creates a [NotFoundException] with an optional log [message].
  const new([super.message]);
}

/// HTTP 429.
final class RateLimitException extends AppException {
  /// Creates a [RateLimitException] with an optional log [message].
  const new([super.message]);
}

/// A local storage read or write failed.
final class CacheException extends AppException {
  /// Creates a [CacheException] with an optional log [message].
  const new([super.message]);
}

/// Location permission was denied, but can be requested again.
final class LocationPermissionDeniedException extends AppException {
  /// Creates a [LocationPermissionDeniedException] with an optional log
  /// [message].
  const new([super.message]);
}

/// Location permission is denied until changed in system settings.
final class LocationPermanentlyDeniedException extends AppException {
  /// Creates a [LocationPermanentlyDeniedException] with an optional log
  /// [message].
  const new([super.message]);
}

/// Device location services are switched off.
final class LocationServiceDisabledException extends AppException {
  /// Creates a [LocationServiceDisabledException] with an optional log
  /// [message].
  const new([super.message]);
}
