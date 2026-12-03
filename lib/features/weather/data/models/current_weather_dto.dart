import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:weather_app/features/weather/data/models/clouds_dto.dart';
import 'package:weather_app/features/weather/data/models/condition_dto.dart';
import 'package:weather_app/features/weather/data/models/current_sys_dto.dart';
import 'package:weather_app/features/weather/data/models/main_dto.dart';
import 'package:weather_app/features/weather/data/models/wind_dto.dart';

part 'current_weather_dto.freezed.dart';
part 'current_weather_dto.g.dart';

/// The `/data/2.5/weather` response.
@freezed
abstract class CurrentWeatherDto with _$CurrentWeatherDto {
  /// Creates the DTO.
  const factory({
    required int dt,
    required String name,
    required MainDto main,
    required WindDto wind,
    required CloudsDto clouds,
    required CurrentSysDto sys,
    required List<ConditionDto> weather,
    required int timezone,
    int? visibility,
  }) = _CurrentWeatherDto;

  /// Reads the JSON.
  factory fromJson(Map<String, Object?> json) =>
      _$CurrentWeatherDtoFromJson(json);
}
