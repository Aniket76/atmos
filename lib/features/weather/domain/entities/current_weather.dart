import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:weather_app/features/weather/domain/entities/weather_condition.dart';

part 'current_weather.freezed.dart';

/// Weather right now at a place. Always metric: °C, m/s, hPa, metres.
@freezed
abstract class CurrentWeather with _$CurrentWeather {
  /// Creates current weather. Times are UTC.
  const factory({
    /// Temperature in °C.
    required double temp,

    /// Perceived temperature in °C.
    required double feelsLike,

    /// Lowest temperature across the area right now, in °C.
    required double tempMin,

    /// Highest temperature across the area right now, in °C.
    required double tempMax,

    /// Relative humidity, 0–100.
    required int humidity,

    /// Sea-level pressure in hPa.
    required int pressure,

    /// Wind speed in m/s.
    required double windSpeed,

    /// Wind direction in degrees, the direction it blows from.
    required int windDeg,

    /// Cloud cover, 0–100.
    required int clouds,

    /// The sky.
    required WeatherCondition condition,

    /// Sunrise, in UTC.
    required DateTime sunrise,

    /// Sunset, in UTC.
    required DateTime sunset,

    /// The city's offset from UTC (D4).
    required Duration timezoneOffset,

    /// Visibility in metres, or null when the API gives none.
    int? visibility,
  }) = _CurrentWeather;
}
