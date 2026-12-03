import 'package:dio/dio.dart';
import 'package:json_annotation/json_annotation.dart';
import 'package:weather_app/core/error/exceptions.dart';

/// Runs a Retrofit [request] and rethrows a failure as its typed
/// [AppException], keeping the original stack trace.
///
/// Remote data sources wrap every client call in this, so nothing above them
/// sees a [DioException]:
///
/// ```dart
/// Future<CurrentWeatherDto> current(double lat, double lon) =>
///     guardRequest(() => _api.current(lat, lon));
/// ```
///
/// `ErrorMapperInterceptor` has already put the right exception in
/// [DioException.error]. The only other cases are a cancelled request and
/// a body the DTOs can't read (a [CheckedFromJsonException], because Retrofit
/// decodes inside the call). Both become a [ServerException].
Future<T> guardRequest<T>(Future<T> Function() request) async {
  try {
    return await request();
  } on DioException catch (e, stackTrace) {
    final exception = switch (e.error) {
      final AppException mapped => mapped,
      _ => ServerException(message: 'Unmapped DioException (${e.type.name})'),
    };
    Error.throwWithStackTrace(exception, stackTrace);
  } on CheckedFromJsonException catch (e, stackTrace) {
    Error.throwWithStackTrace(
      ServerException(message: 'Unreadable payload: ${e.key}'),
      stackTrace,
    );
  }
}
