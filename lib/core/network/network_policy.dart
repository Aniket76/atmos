import 'package:dio/dio.dart';

/// Timeouts and retry rules shared by every OpenWeather request.
///
/// The free plan has a per-minute quota, so only failures that a second
/// attempt can fix are retried: no connection, a timeout, or a 5xx.
abstract final class NetworkPolicy {
  /// Connect and receive timeout for each attempt.
  static const timeout = Duration(seconds: 10);

  /// Retries after the first attempt, so at most three requests in total.
  static const retries = 2;

  /// The wait before retry 1 and before retry 2.
  static const retryDelays = [Duration(seconds: 1), Duration(seconds: 3)];

  /// Whether [error] is worth another attempt.
  ///
  /// Never a 4xx: a 401 or 404 won't change on a retry, and retrying a 429
  /// spends more of the quota that just ran out. A cancelled request, a bad
  /// certificate and an unreadable payload (Dio's `unknown`, or decoding past
  /// `transformTimeout`) won't change either.
  ///
  /// Matches dio_smart_retry's `RetryEvaluator`, which also passes the attempt
  /// number; the decision doesn't depend on it.
  static bool shouldRetry(DioException error, int attempt) =>
      switch (error.type) {
        DioExceptionType.connectionError ||
        DioExceptionType.connectionTimeout ||
        DioExceptionType.sendTimeout ||
        DioExceptionType.receiveTimeout => true,
        DioExceptionType.badResponse => _isServerError(
          error.response?.statusCode,
        ),
        DioExceptionType.cancel ||
        DioExceptionType.badCertificate ||
        DioExceptionType.unknown ||
        DioExceptionType.transformTimeout => false,
      };

  static bool _isServerError(int? statusCode) =>
      statusCode != null && statusCode >= 500 && statusCode < 600;
}
