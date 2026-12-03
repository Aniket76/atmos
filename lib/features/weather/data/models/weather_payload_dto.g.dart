// GENERATED CODE - DO NOT MODIFY BY HAND

// coverage:ignore-file

part of 'weather_payload_dto.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_WeatherPayloadDto _$WeatherPayloadDtoFromJson(Map<String, dynamic> json) =>
    $checkedCreate('_WeatherPayloadDto', json, ($checkedConvert) {
      final val = _WeatherPayloadDto(
        current: $checkedConvert(
          'current',
          (v) => CurrentWeatherDto.fromJson(v as Map<String, dynamic>),
        ),
        forecast: $checkedConvert(
          'forecast',
          (v) => ForecastResponseDto.fromJson(v as Map<String, dynamic>),
        ),
        air: $checkedConvert(
          'air',
          (v) => v == null
              ? null
              : AirPollutionDto.fromJson(v as Map<String, dynamic>),
        ),
      );
      return val;
    });

Map<String, dynamic> _$WeatherPayloadDtoToJson(_WeatherPayloadDto instance) =>
    <String, dynamic>{
      'current': instance.current.toJson(),
      'forecast': instance.forecast.toJson(),
      'air': instance.air?.toJson(),
    };
