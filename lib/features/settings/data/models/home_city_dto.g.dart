// GENERATED CODE - DO NOT MODIFY BY HAND

// coverage:ignore-file

part of 'home_city_dto.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_HomeCityDto _$HomeCityDtoFromJson(Map<String, dynamic> json) =>
    $checkedCreate('_HomeCityDto', json, ($checkedConvert) {
      final val = _HomeCityDto(
        name: $checkedConvert('name', (v) => v as String),
        country: $checkedConvert('country', (v) => v as String),
        lat: $checkedConvert('lat', (v) => (v as num).toDouble()),
        lon: $checkedConvert('lon', (v) => (v as num).toDouble()),
        state: $checkedConvert('state', (v) => v as String?),
      );
      return val;
    });

Map<String, dynamic> _$HomeCityDtoToJson(_HomeCityDto instance) =>
    <String, dynamic>{
      'name': instance.name,
      'country': instance.country,
      'lat': instance.lat,
      'lon': instance.lon,
      'state': instance.state,
    };
