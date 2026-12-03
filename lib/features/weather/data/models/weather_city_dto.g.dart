// GENERATED CODE - DO NOT MODIFY BY HAND

// coverage:ignore-file

part of 'weather_city_dto.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_WeatherCityDto _$WeatherCityDtoFromJson(Map<String, dynamic> json) =>
    $checkedCreate('_WeatherCityDto', json, ($checkedConvert) {
      final val = _WeatherCityDto(
        name: $checkedConvert('name', (v) => v as String),
        country: $checkedConvert('country', (v) => v as String),
        lat: $checkedConvert('lat', (v) => (v as num).toDouble()),
        lon: $checkedConvert('lon', (v) => (v as num).toDouble()),
        state: $checkedConvert('state', (v) => v as String?),
      );
      return val;
    });

Map<String, dynamic> _$WeatherCityDtoToJson(_WeatherCityDto instance) =>
    <String, dynamic>{
      'name': instance.name,
      'country': instance.country,
      'lat': instance.lat,
      'lon': instance.lon,
      'state': instance.state,
    };
