import 'package:dio/dio.dart';
import 'package:weather_app/core/error/exceptions.dart';

/// Puts the matching [AppException] into [DioException.error], so data
/// sources only rethrow it (see `guardRequest`).
///
/// Last in the chain, so it sees only the error that outlived the retries.
/// A cancelled request passes through unchanged, and so does an error that is
/// already mapped (a retry runs the whole chain again).
class ErrorMapperInterceptor extends Interceptor {
  /// Creates the interceptor.
  const new();

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    final exception = err.error is AppException ? null : exceptionFor(err);
    handler.next(exception == null ? err : err.copyWith(error: exception));
  }

  /// The [AppException] for [error], or null for a cancelled request.
  ///
  /// The log message names the method and path only: the query string holds
  /// the API key.
  static AppException? exceptionFor(DioException error) {
    final options = error.requestOptions;
    final request = '${options.method} ${options.path}';
    return switch (error.type) {
      DioExceptionType.connectionError ||
      DioExceptionType.connectionTimeout ||
      DioExceptionType.sendTimeout ||
      DioExceptionType.receiveTimeout ||
      DioExceptionType.badCertificate => NetworkException(request),
      DioExceptionType.badResponse => _exceptionForStatus(
        error.response?.statusCode,
        request,
      ),
      // The body arrived but couldn't be read: Dio's catch-all (for example
      // invalid JSON), or decoding ran past `transformTimeout`.
      DioExceptionType.unknown ||
      DioExceptionType.transformTimeout => ServerException(message: request),
      DioExceptionType.cancel => null,
    };
  }

  static AppException _exceptionForStatus(int? statusCode, String request) =>
      switch (statusCode) {
        401 => UnauthorizedException(request),
        404 => NotFoundException(request),
        429 => RateLimitException(request),
        _ => ServerException(statusCode: statusCode, message: request),
      };
}
