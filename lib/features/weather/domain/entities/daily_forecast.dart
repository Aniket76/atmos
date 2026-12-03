import 'dart:math' as math;

import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:weather_app/features/weather/domain/entities/forecast_slot.dart';
import 'package:weather_app/features/weather/domain/entities/weather_condition.dart';

part 'daily_forecast.freezed.dart';

/// One day of the forecast, built from 3-hour slots by the D5 aggregator.
@freezed
abstract class DailyForecast with _$DailyForecast {
  /// Creates a day.
  const factory({
    /// The city-local calendar date, as a UTC-midnight `DateTime`.
    required DateTime date,

    /// Lowest temperature in °C.
    required double min,

    /// Highest temperature in °C.
    required double max,

    /// The day's main condition.
    required WeatherCondition dominantCondition,

    /// The slots that fall on this day, in time order.
    required List<ForecastSlot> slots,

    /// Whether this is the city-local today.
    required bool isToday,
  }) = _DailyForecast;

  // Freezed needs this to let the class have members.
  const new _();

  /// The highest chance of precipitation among the slots, 0–1.
  double get pop =>
      slots.isEmpty ? 0 : slots.map((s) => s.pop).reduce(math.max);
}
