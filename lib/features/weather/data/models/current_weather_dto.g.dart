// GENERATED CODE - DO NOT MODIFY BY HAND

// coverage:ignore-file

part of 'current_weather_dto.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_CurrentWeatherDto _$CurrentWeatherDtoFromJson(Map<String, dynamic> json) =>
    $checkedCreate('_CurrentWeatherDto', json, ($checkedConvert) {
      final val = _CurrentWeatherDto(
        dt: $checkedConvert('dt', (v) => (v as num).toInt()),
        name: $checkedConvert('name', (v) => v as String),
        main: $checkedConvert(
          'main',
          (v) => MainDto.fromJson(v as Map<String, dynamic>),
        ),
        wind: $checkedConvert(
          'wind',
          (v) => WindDto.fromJson(v as Map<String, dynamic>),
        ),
        clouds: $checkedConvert(
          'clouds',
          (v) => CloudsDto.fromJson(v as Map<String, dynamic>),
        ),
        sys: $checkedConvert(
          'sys',
          (v) => CurrentSysDto.fromJson(v as Map<String, dynamic>),
        ),
        weather: $checkedConvert(
          'weather',
          (v) => (v as List<dynamic>)
              .map((e) => ConditionDto.fromJson(e as Map<String, dynamic>))
              .toList(),
        ),
        timezone: $checkedConvert('timezone', (v) => (v as num).toInt()),
        visibility: $checkedConvert('visibility', (v) => (v as num?)?.toInt()),
      );
      return val;
    });

Map<String, dynamic> _$CurrentWeatherDtoToJson(_CurrentWeatherDto instance) =>
    <String, dynamic>{
      'dt': instance.dt,
      'name': instance.name,
      'main': instance.main.toJson(),
      'wind': instance.wind.toJson(),
      'clouds': instance.clouds.toJson(),
      'sys': instance.sys.toJson(),
      'weather': instance.weather.map((e) => e.toJson()).toList(),
      'timezone': instance.timezone,
      'visibility': instance.visibility,
    };
