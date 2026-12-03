// GENERATED CODE - DO NOT MODIFY BY HAND

// coverage:ignore-file

part of 'city_dto.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_CityDto _$CityDtoFromJson(Map<String, dynamic> json) =>
    $checkedCreate('_CityDto', json, ($checkedConvert) {
      final val = _CityDto(
        name: $checkedConvert('name', (v) => v as String),
        country: $checkedConvert('country', (v) => v as String),
        lat: $checkedConvert('lat', (v) => (v as num).toDouble()),
        lon: $checkedConvert('lon', (v) => (v as num).toDouble()),
        state: $checkedConvert('state', (v) => v as String?),
      );
      return val;
    });

Map<String, dynamic> _$CityDtoToJson(_CityDto instance) => <String, dynamic>{
  'name': instance.name,
  'country': instance.country,
  'lat': instance.lat,
  'lon': instance.lon,
  'state': instance.state,
};
