import 'package:weather_app/core/error/exceptions.dart';
import 'package:weather_app/features/location/domain/entities/city.dart';
import 'package:weather_app/features/weather/data/models/air_pollution_dto.dart';
import 'package:weather_app/features/weather/data/models/condition_dto.dart';
import 'package:weather_app/features/weather/data/models/current_weather_dto.dart';
import 'package:weather_app/features/weather/data/models/forecast_item_dto.dart';
import 'package:weather_app/features/weather/data/models/weather_payload_dto.dart';
import 'package:weather_app/features/weather/domain/entities/air_quality.dart';
import 'package:weather_app/features/weather/domain/entities/condition_group.dart';
import 'package:weather_app/features/weather/domain/entities/current_weather.dart';
import 'package:weather_app/features/weather/domain/entities/forecast_slot.dart';
import 'package:weather_app/features/weather/domain/entities/weather_condition.dart';
import 'package:weather_app/features/weather/domain/entities/weather_snapshot.dart';

/// Unix seconds as a UTC `DateTime`. Times stay in UTC and are shifted by the
/// city's offset only when shown (D4).
DateTime _utc(int seconds) =>
    DateTime.fromMillisecondsSinceEpoch(seconds * 1000, isUtc: true);

/// Converts a condition DTO into an entity.
extension ConditionDtoToEntity on ConditionDto {
  /// The condition, with day or night from the caller.
  WeatherCondition toEntity({required bool isDay}) => WeatherCondition(
    code: id,
    group: ConditionGroup.fromCode(id),
    isDay: isDay,
  );
}

/// Converts the current weather response into an entity.
extension CurrentWeatherDtoToEntity on CurrentWeatherDto {
  /// The current weather. Throws a [ServerException] when the response has
  /// no condition.
  CurrentWeather toEntity() {
    final first = weather.firstOrNull;
    if (first == null) {
      throw const ServerException(message: 'No condition in current weather');
    }
    return CurrentWeather(
      temp: main.temp,
      feelsLike: main.feelsLike,
      tempMin: main.tempMin,
      tempMax: main.tempMax,
      humidity: main.humidity,
      pressure: main.pressure,
      windSpeed: wind.speed,
      windDeg: wind.deg ?? 0,
      clouds: clouds.all,
      condition: first.toEntity(isDay: first.icon.endsWith('d')),
      sunrise: _utc(sys.sunrise),
      sunset: _utc(sys.sunset),
      timezoneOffset: Duration(seconds: timezone),
      visibility: visibility,
    );
  }
}

/// Converts a forecast entry into an entity.
extension ForecastItemDtoToEntity on ForecastItemDto {
  /// The slot. Throws a [ServerException] when the entry has no condition.
  ForecastSlot toEntity() {
    final first = weather.firstOrNull;
    if (first == null) {
      throw const ServerException(message: 'No condition in forecast entry');
    }
    return ForecastSlot(
      time: _utc(dt),
      temp: main.temp,
      condition: first.toEntity(isDay: sys.pod == 'd'),
      pop: pop ?? 0,
      windSpeed: wind.speed,
      humidity: main.humidity,
    );
  }
}

/// Converts the air pollution response into an entity.
extension AirPollutionDtoToEntity on AirPollutionDto {
  /// The air quality, or null when the list is empty. The index is clamped
  /// to 1–5.
  AirQuality? toEntity() {
    final item = items.firstOrNull;
    if (item == null) return null;
    return AirQuality(
      aqi: item.main.aqi.clamp(1, 5),
      pm25: item.components.pm25,
      pm10: item.components.pm10,
      o3: item.components.o3,
      no2: item.components.no2,
      so2: item.components.so2,
      co: item.components.co,
    );
  }
}

/// Converts the whole cached payload into a snapshot.
extension WeatherPayloadDtoToSnapshot on WeatherPayloadDto {
  /// The snapshot for [city], fetched at [fetchedAt].
  WeatherSnapshot toSnapshot({
    required City city,
    required DateTime fetchedAt,
  }) => WeatherSnapshot(
    city: city,
    current: current.toEntity(),
    forecast: [for (final item in forecast.items) item.toEntity()],
    fetchedAt: fetchedAt,
    airQuality: air?.toEntity(),
  );
}
