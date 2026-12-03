import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:weather_app/features/weather/data/models/air_pollution_dto.dart';
import 'package:weather_app/features/weather/data/models/current_weather_dto.dart';
import 'package:weather_app/features/weather/data/models/forecast_response_dto.dart';

part 'weather_payload_dto.freezed.dart';
part 'weather_payload_dto.g.dart';

/// The cached weather payload, in the API's own shape: current, forecast and
/// air quality together. Stored as `payloadJson`, so **never rename a field**,
/// or saved caches stop loading.
@freezed
abstract class WeatherPayloadDto with _$WeatherPayloadDto {
  /// Creates the DTO.
  const factory({
    required CurrentWeatherDto current,
    required ForecastResponseDto forecast,
    AirPollutionDto? air,
  }) = _WeatherPayloadDto;

  /// Reads the JSON.
  factory fromJson(Map<String, Object?> json) =>
      _$WeatherPayloadDtoFromJson(json);
}
