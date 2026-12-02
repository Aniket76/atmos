import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:dio/dio.dart';
import 'package:geolocator/geolocator.dart';
import 'package:injectable/injectable.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:talker_flutter/talker_flutter.dart';
import 'package:weather_app/core/config/app_config.dart';
import 'package:weather_app/core/monitoring/app_logger.dart';
import 'package:weather_app/core/network/dio_factory.dart';
import 'package:weather_app/core/storage/preferences/preference_key.dart';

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

  /// Saved preferences, loaded into memory before `runApp`, so settings are
  /// ready for the first frame (F1). Only [PreferenceKey]s are loaded.
  @preResolve
  @singleton
  Future<SharedPreferencesWithCache> preferences() =>
      SharedPreferencesWithCache.create(
        cacheOptions: SharedPreferencesWithCacheOptions(
          allowList: PreferenceKey.allowList,
        ),
      );

  /// The connectivity plugin, behind `NetworkInfo`.
  @lazySingleton
  Connectivity get connectivity => Connectivity();

  /// The geolocator plugin, behind `LocationService`.
  @lazySingleton
  GeolocatorPlatform get geolocator => GeolocatorPlatform.instance;
}
