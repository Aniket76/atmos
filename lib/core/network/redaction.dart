import 'package:weather_app/core/network/interceptors/api_key_interceptor.dart';

final _apiKeyValue = RegExp('([?&]${ApiKeyInterceptor.apiKeyParam}=)[^&#\\s]*');

/// Replaces the value of every `appid` query parameter in [text] with `***`.
///
/// Anything network-related that reaches the log goes through this: request
/// URLs carry the key once `ApiKeyInterceptor` has run, and some platform
/// errors (`HttpException`) quote the full URL.
String redactApiKey(String text) =>
    text.replaceAllMapped(_apiKeyValue, (match) => '${match[1]}***');
