import 'package:weather_app/features/location/domain/entities/city.dart';
import 'package:weather_app/features/weather/domain/entities/condition_group.dart';
import 'package:weather_app/features/weather/domain/entities/current_weather.dart';
import 'package:weather_app/features/weather/domain/entities/daily_forecast.dart';
import 'package:weather_app/features/weather/domain/entities/forecast_slot.dart';
import 'package:weather_app/features/weather/domain/entities/weather_bundle.dart';
import 'package:weather_app/features/weather/domain/entities/weather_condition.dart';
import 'package:weather_app/features/weather/domain/entities/weather_snapshot.dart';

/// Pune, the city every weather test uses unless it needs another.
const pune = City(
  name: 'Pune',
  state: 'Maharashtra',
  country: 'IN',
  lat: 18.5204,
  lon: 73.8567,
);

/// A condition for [code], in the matching group. Day unless [isDay] is false.
WeatherCondition condition(int code, {bool isDay = true}) => WeatherCondition(
  code: code,
  group: ConditionGroup.fromCode(code),
  isDay: isDay,
);

/// A forecast slot at [time]. Defaults: 20 °C, clear (800), no rain, day,
/// 3 m/s wind and 50 % humidity.
ForecastSlot slot(
  DateTime time, {
  double temp = 20,
  int code = 800,
  double pop = 0,
  bool isDay = true,
  double windSpeed = 3,
  int humidity = 50,
}) => ForecastSlot(
  time: time,
  temp: temp,
  condition: condition(code, isDay: isDay),
  pop: pop,
  windSpeed: windSpeed,
  humidity: humidity,
);

/// A day for Day detail tests. 2026-12-01 is a Tuesday. The dominant condition
/// is always a day one, as the aggregator builds it.
DailyForecast dailyForecast({
  DateTime? date,
  double min = 20,
  double max = 30,
  int code = 800,
  List<ForecastSlot> slots = const [],
  bool isToday = false,
}) => DailyForecast(
  date: date ?? DateTime.utc(2026, 12),
  min: min,
  max: max,
  dominantCondition: condition(code),
  slots: slots,
  isToday: isToday,
);

/// Current weather in Pune. Defaults: 28 °C, partly cloudy (802), +05:30,
/// sunrise 00:30 UTC and sunset 12:30 UTC on 2026-12-03.
CurrentWeather currentWeather({
  double temp = 28,
  int code = 802,
  bool isDay = true,
  Duration timezoneOffset = const Duration(hours: 5, minutes: 30),
  int? visibility = 10000,
}) => CurrentWeather(
  temp: temp,
  feelsLike: temp + 1,
  tempMin: temp - 3,
  tempMax: temp + 3,
  humidity: 60,
  pressure: 1012,
  windSpeed: 4,
  windDeg: 300,
  clouds: 40,
  condition: condition(code, isDay: isDay),
  sunrise: DateTime.utc(2026, 12, 3, 0, 30),
  sunset: DateTime.utc(2026, 12, 3, 12, 30),
  timezoneOffset: timezoneOffset,
  visibility: visibility,
);

/// A snapshot for Pune fetched at [fetchedAt] (default 2026-12-03 06:00 UTC)
/// with the given [forecast] (default none) and no air quality.
WeatherSnapshot snapshot({
  DateTime? fetchedAt,
  List<ForecastSlot> forecast = const [],
}) => WeatherSnapshot(
  city: pune,
  current: currentWeather(),
  forecast: forecast,
  fetchedAt: fetchedAt ?? DateTime.utc(2026, 12, 3, 6),
);

/// A fresh bundle for Pune built from the placeholder, with [isStale] and
/// [daily] overridable.
WeatherBundle bundle({bool isStale = false, List<DailyForecast>? daily}) {
  final base = WeatherBundle.placeholder();
  return base.copyWith(
    city: pune,
    isStale: isStale,
    daily: daily ?? base.daily,
  );
}
