import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:weather_app/features/weather/domain/entities/weather_condition.dart';

part 'forecast_slot.freezed.dart';

/// One 3-hour step of the forecast. Always metric.
@freezed
abstract class ForecastSlot with _$ForecastSlot {
  /// Creates a slot starting at [time].
  const factory({
    /// The start of the step, in UTC.
    required DateTime time,

    /// Temperature in °C.
    required double temp,

    /// The sky.
    required WeatherCondition condition,

    /// Chance of precipitation, 0–1.
    required double pop,

    /// Wind speed in m/s.
    required double windSpeed,

    /// Relative humidity, 0–100.
    required int humidity,
  }) = _ForecastSlot;
}
