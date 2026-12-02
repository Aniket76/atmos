import 'package:dio/dio.dart';
import 'package:talker_dio_logger/dio_logs.dart';
import 'package:talker_dio_logger/talker_dio_logger.dart';
import 'package:talker_flutter/talker_flutter.dart';
import 'package:weather_app/core/network/redaction.dart';

/// Logs every request, response and error to Talker, with the API key hidden.
///
/// Used instead of `TalkerDioLogger`, which logs the full URL: this runs after
/// `ApiKeyInterceptor`, so the URL carries `appid` and the key would show up
/// in the dev log viewer. It writes talker_dio_logger's own log entries, so
/// the viewer shows them exactly as it would show `TalkerDioLogger`'s.
class TalkerLogInterceptor extends Interceptor {
  /// Creates an interceptor that writes to [_talker].
  new(this._talker, {this.settings = const TalkerDioLoggerSettings()}) {
    _talker.settings.registerKeys(const [
      TalkerKey.httpRequest,
      TalkerKey.httpResponse,
      TalkerKey.httpError,
    ]);
  }

  // dio_smart_retry sends a retry through the whole chain again with the same
  // RequestOptions, so the final error passes this interceptor once per
  // attempt. A flag on those options keeps it to one entry; each request
  // clears it, because every attempt's request comes before the final error.
  static const _errorLoggedKey = 'talker_log_interceptor.error_logged';

  final Talker _talker;

  /// What each entry includes. Defaults match `TalkerDioLogger`.
  final TalkerDioLoggerSettings settings;

  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    options.extra.remove(_errorLoggedKey);
    _talker.logCustom(
      DioRequestLog(
        redactApiKey('${options.uri}'),
        requestOptions: options,
        settings: settings,
      ),
    );
    handler.next(options);
  }

  @override
  void onResponse(
    Response<dynamic> response,
    ResponseInterceptorHandler handler,
  ) {
    _talker.logCustom(
      DioResponseLog(
        redactApiKey('${response.requestOptions.uri}'),
        response: response,
        settings: settings,
      ),
    );
    handler.next(response);
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    final extra = err.requestOptions.extra;
    if (extra[_errorLoggedKey] != true) {
      extra[_errorLoggedKey] = true;
      final message = err.message;
      _talker.logCustom(
        DioErrorLog(
          redactApiKey('${err.requestOptions.uri}'),
          dioException: err.copyWith(
            message: message == null ? null : redactApiKey(message),
          ),
          settings: settings,
        ),
      );
    }
    handler.next(err);
  }
}
