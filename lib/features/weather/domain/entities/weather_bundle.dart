import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:weather_app/features/location/domain/entities/city.dart';
import 'package:weather_app/features/weather/domain/entities/air_quality.dart';
import 'package:weather_app/features/weather/domain/entities/condition_group.dart';
import 'package:weather_app/features/weather/domain/entities/current_weather.dart';
import 'package:weather_app/features/weather/domain/entities/daily_forecast.dart';
import 'package:weather_app/features/weather/domain/entities/forecast_slot.dart';
import 'package:weather_app/features/weather/domain/entities/weather_condition.dart';
import 'package:weather_app/features/weather/domain/entities/weather_snapshot.dart';

part 'weather_bundle.freezed.dart';

/// Everything the weather view shows for one city at one moment.
@freezed
abstract class WeatherBundle with _$WeatherBundle {
  /// Creates a bundle.
  const factory({
    /// The place the weather is for.
    required City city,

    /// Weather right now.
    required CurrentWeather current,

    /// The next forecast slots after now, at most [hourlyCount].
    required List<ForecastSlot> hourly,

    /// Up to [dailyCount] days, built by the D5 aggregator.
    required List<DailyForecast> daily,

    /// When the data was fetched, in UTC.
    required DateTime fetchedAt,

    /// Whether the data is older than [staleAfter] (D1).
    required bool isStale,

    /// Air quality, or null when unavailable.
    AirQuality? airQuality,
  }) = _WeatherBundle;

  /// Builds the bundle for [s] as seen at [now], with the [daily] rows the
  /// aggregator made from it.
  factory assemble(
    WeatherSnapshot s, {
    required DateTime now,
    required List<DailyForecast> daily,
  }) {
    final upcoming = s.forecast.where((x) => x.time.isAfter(now)).toList()
      ..sort((a, b) => a.time.compareTo(b.time));
    return WeatherBundle(
      city: s.city,
      current: s.current,
      hourly: upcoming.take(hourlyCount).toList(),
      daily: daily,
      fetchedAt: s.fetchedAt,
      isStale: _isStale(s.fetchedAt, now),
      airQuality: s.airQuality,
    );
  }

  /// A fixed bundle for the loading skeleton only (DESIGN.md §5.1): its
  /// values are drawn as bones and never read.
  factory placeholder() {
    final start = DateTime.utc(2026, 1, 1, 3);
    final partlyCloudy = WeatherCondition(
      code: 802,
      group: ConditionGroup.fromCode(802),
      isDay: true,
    );
    return WeatherBundle(
      city: const City(
        name: 'Pune',
        state: 'Maharashtra',
        country: 'IN',
        lat: 18.52,
        lon: 73.86,
      ),
      current: CurrentWeather(
        temp: 28,
        feelsLike: 29,
        tempMin: 24,
        tempMax: 31,
        humidity: 60,
        pressure: 1012,
        windSpeed: 4,
        windDeg: 300,
        clouds: 40,
        condition: partlyCloudy,
        sunrise: DateTime.utc(2026, 1, 1, 1),
        sunset: DateTime.utc(2026, 1, 1, 12),
        timezoneOffset: const Duration(hours: 5, minutes: 30),
        visibility: 10000,
      ),
      hourly: [
        for (var i = 0; i < hourlyCount; i++)
          ForecastSlot(
            time: start.add(Duration(hours: 3 * i)),
            temp: 28,
            condition: partlyCloudy,
            pop: 0.2,
            windSpeed: 4,
            humidity: 60,
          ),
      ],
      daily: [
        for (var i = 0; i < dailyCount; i++)
          DailyForecast(
            date: DateTime.utc(2026, 1, 1 + i),
            min: 22,
            max: 30,
            dominantCondition: partlyCloudy,
            slots: const [],
            isToday: i == 0,
          ),
      ],
      fetchedAt: DateTime.utc(2026, 1, 1, 2),
      isStale: false,
      airQuality: const AirQuality(
        aqi: 3,
        pm25: 20,
        pm10: 30,
        o3: 40,
        no2: 10,
        so2: 5,
        co: 300,
      ),
    );
  }

  const new _();

  /// Data older than this is stale (D1).
  static const staleAfter = Duration(minutes: 10);

  /// How many slots the hourly strip holds.
  static const hourlyCount = 8;

  /// How many days the forecast shows.
  static const dailyCount = 5;

  /// This bundle with [isStale] recomputed for [now], used when a refresh
  /// fails and the old data stays on screen.
  WeatherBundle restampedAt(DateTime now) =>
      copyWith(isStale: _isStale(fetchedAt, now));

  /// Today's high and low: the Today row when there is one, otherwise the
  /// current spread across the area (Q11).
  ({double high, double low}) get todayHighLow => switch (daily.firstOrNull) {
    DailyForecast(isToday: true, :final max, :final min) => (
      high: max,
      low: min,
    ),
    _ => (high: current.tempMax, low: current.tempMin),
  };

  // Strictly greater: data exactly 10 minutes old is still fresh.
  static bool _isStale(DateTime fetchedAt, DateTime now) =>
      now.difference(fetchedAt) > staleAfter;
}
