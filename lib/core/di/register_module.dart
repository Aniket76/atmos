import 'package:dio/dio.dart';
import 'package:injectable/injectable.dart';
import 'package:talker_flutter/talker_flutter.dart';
import 'package:weather_app/core/config/app_config.dart';
import 'package:weather_app/core/monitoring/app_logger.dart';
import 'package:weather_app/core/network/dio_factory.dart';

/// Registers third-party instances, which can't carry injectable annotations.
///
/// Classes we own are annotated where they're declared instead.
@module
abstract class RegisterModule {
  /// The one [Talker], with the flavor's log level.
  @lazySingleton
  Talker talker(AppConfig config) => AppLogger.createTalker(config.flavor);

  /// The one [Dio], with the OpenWeather base URL and the interceptor chain.
  /// Each feature's Retrofit client is built on it.
  @lazySingleton
  Dio dio(AppConfig config, AppLogger logger) =>
      createDio(config: config, logger: logger);
}
