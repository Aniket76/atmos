import 'package:dio/dio.dart';
import 'package:dio_smart_retry/dio_smart_retry.dart';
import 'package:weather_app/core/config/app_config.dart';
import 'package:weather_app/core/monitoring/app_logger.dart';
import 'package:weather_app/core/network/interceptors/api_key_interceptor.dart';
import 'package:weather_app/core/network/interceptors/error_mapper_interceptor.dart';
import 'package:weather_app/core/network/interceptors/talker_log_interceptor.dart';
import 'package:weather_app/core/network/network_policy.dart';
import 'package:weather_app/core/network/redaction.dart';

/// Builds the app's one [Dio], shared by every feature's Retrofit client.
///
/// The interceptor order is fixed (project-overview §11): ApiKey → Retry →
/// Talker logger → ErrorMapper. ErrorMapper comes last so it maps only the
/// error left after the retries.
///
/// [retryDelays] exists for tests, which pass zero delays; the app always
/// uses [NetworkPolicy.retryDelays].
Dio createDio({
  required AppConfig config,
  required AppLogger logger,
  List<Duration> retryDelays = NetworkPolicy.retryDelays,
}) {
  final dio = Dio(
    BaseOptions(
      baseUrl: config.openWeatherBaseUrl,
      connectTimeout: NetworkPolicy.timeout,
      receiveTimeout: NetworkPolicy.timeout,
    ),
  );
  dio.interceptors.addAll([
    ApiKeyInterceptor(config.openWeatherApiKey),
    RetryInterceptor(
      dio: dio,
      retries: NetworkPolicy.retries,
      retryDelays: retryDelays,
      retryEvaluator: NetworkPolicy.shouldRetry,
      // The message quotes the raw error, which can contain the full URL.
      logPrint: (message) => logger.warning(redactApiKey(message)),
    ),
    TalkerLogInterceptor(logger.talker),
    const ErrorMapperInterceptor(),
  ]);
  return dio;
}
