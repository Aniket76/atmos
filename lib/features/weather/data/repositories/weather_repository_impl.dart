import 'dart:async';
import 'dart:convert';

import 'package:injectable/injectable.dart';
import 'package:weather_app/core/error/exceptions.dart';
import 'package:weather_app/core/error/result.dart';
import 'package:weather_app/core/error/result_guard.dart';
import 'package:weather_app/core/location/coordinates.dart';
import 'package:weather_app/core/monitoring/app_logger.dart';
import 'package:weather_app/core/utils/clock.dart';
import 'package:weather_app/features/location/domain/entities/city.dart';
import 'package:weather_app/features/weather/data/datasources/weather_cache_key.dart';
import 'package:weather_app/features/weather/data/datasources/weather_local_data_source.dart';
import 'package:weather_app/features/weather/data/datasources/weather_remote_data_source.dart';
import 'package:weather_app/features/weather/data/mappers/weather_city_mapper.dart';
import 'package:weather_app/features/weather/data/mappers/weather_mapper.dart';
import 'package:weather_app/features/weather/data/models/air_pollution_dto.dart';
import 'package:weather_app/features/weather/data/models/current_weather_dto.dart';
import 'package:weather_app/features/weather/data/models/forecast_response_dto.dart';
import 'package:weather_app/features/weather/data/models/weather_city_dto.dart';
import 'package:weather_app/features/weather/data/models/weather_payload_dto.dart';
import 'package:weather_app/features/weather/domain/entities/weather_snapshot.dart';
import 'package:weather_app/features/weather/domain/repositories/weather_repository.dart';

/// What `(currentFuture, forecastFuture).wait` throws when a call fails.
typedef _FetchWaitError =
    ParallelWaitError<
      (CurrentWeatherDto?, ForecastResponseDto?),
      (AsyncError?, AsyncError?)
    >;

/// [WeatherRepository] over the OpenWeather API and the Drift cache.
@LazySingleton(as: WeatherRepository)
class WeatherRepositoryImpl implements WeatherRepository {
  /// Creates a repository.
  new(this._remote, this._local, this._clock, this._logger);

  final WeatherRemoteDataSource _remote;
  final WeatherLocalDataSource _local;
  final Clock _clock;
  final AppLogger _logger;

  @override
  Future<Result<WeatherSnapshot?>> getCached(Coordinates coordinates) =>
      guardResult(() async {
        final row = await _local.read(
          weatherCacheKey(coordinates.lat, coordinates.lon),
        );
        if (row == null) return null;
        try {
          if ((jsonDecode(row.cityJson), jsonDecode(row.payloadJson)) case (
            final Map<String, Object?> city,
            final Map<String, Object?> payload,
          )) {
            return WeatherPayloadDto.fromJson(payload).toSnapshot(
              city: WeatherCityDto.fromJson(city).toEntity(),
              fetchedAt: row.fetchedAt.toUtc(),
            );
          }
        } on Exception catch (e, stackTrace) {
          // FormatException, CheckedFromJsonException and the mapper's
          // ServerException all mean the same thing here: a damaged row.
          Error.throwWithStackTrace(
            CacheException('Unreadable cached weather: $e'),
            stackTrace,
          );
        }
        throw const CacheException('Cached weather is not a JSON object');
      });

  @override
  Future<Result<WeatherSnapshot>> fetch(City city) => guardResult(() async {
    // Started together so the three calls run in parallel.
    final currentFuture = _remote.current(city.lat, city.lon);
    final forecastFuture = _remote.forecast(city.lat, city.lon);
    final airFuture = _airOrNull(city);

    final CurrentWeatherDto current;
    final ForecastResponseDto forecast;
    try {
      // The record `.wait` handles both futures, so neither error goes
      // unhandled when both fail.
      (current, forecast) = await (currentFuture, forecastFuture).wait;
      // The record `.wait` reports failures as a ParallelWaitError (an Error);
      // it is unwrapped and rethrown right below.
      // ignore: avoid_catching_errors
    } on _FetchWaitError catch (e) {
      // The current weather's error wins: it is what the user waits for.
      final first = e.errors.$1 ?? e.errors.$2!;
      Error.throwWithStackTrace(first.error, first.stackTrace);
    }
    final air = await airFuture;
    final fetchedAt = _clock.now();

    final payload = WeatherPayloadDto(
      current: current,
      forecast: forecast,
      air: air,
    );
    // Mapped before the write, so a payload we can't read is never cached.
    final snapshot = payload.toSnapshot(city: city, fetchedAt: fetchedAt);

    final rawAqi = air?.items.firstOrNull?.main.aqi;
    if (rawAqi != null && (rawAqi < 1 || rawAqi > 5)) {
      _logger.warning('Air quality index $rawAqi is outside 1-5; clamped');
    }

    try {
      await _local.write(
        key: weatherCacheKey(city.lat, city.lon),
        cityJson: jsonEncode(city.toWeatherCityDto().toJson()),
        payloadJson: jsonEncode(payload.toJson()),
        fetchedAt: fetchedAt,
      );
    } on CacheException catch (e) {
      // The fresh data is still good; only the next cold start loses out.
      _logger.warning('Could not cache weather: $e');
    }
    return snapshot;
  });

  @override
  Future<Result<void>> clearCache() => guardResult(_local.clear);

  /// Air quality is optional: Home hides its card instead of failing (Q14).
  Future<AirPollutionDto?> _airOrNull(City city) async {
    try {
      return await _remote.airPollution(city.lat, city.lon);
    } on AppException catch (e) {
      _logger.warning('Air quality unavailable: $e');
      return null;
    }
  }
}
