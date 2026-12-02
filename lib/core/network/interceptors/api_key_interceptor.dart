import 'package:dio/dio.dart';

/// Adds the OpenWeather API key and metric units to every request.
///
/// Units are always metric (D2): the UI converts, so switching units never
/// refetches. `lang` is never sent (D3): condition codes map to our own ARB
/// strings, so it's removed here even if a caller adds it.
class ApiKeyInterceptor extends Interceptor {
  /// Creates an interceptor that sends [_apiKey] as [apiKeyParam].
  const new(this._apiKey);

  /// Query parameter that carries the API key. Log redaction matches it too.
  static const apiKeyParam = 'appid';

  /// Query parameter for the unit system.
  static const unitsParam = 'units';

  /// Query parameter for OpenWeather's own translations. Never sent (D3).
  static const langParam = 'lang';

  final String _apiKey;

  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    // A fresh map: a caller's query map may be unmodifiable.
    options.queryParameters = {
      ...options.queryParameters,
      apiKeyParam: _apiKey,
      unitsParam: 'metric',
    }..remove(langParam);
    handler.next(options);
  }
}
