// GENERATED CODE - DO NOT MODIFY BY HAND

// coverage:ignore-file

part of 'home_city_dto.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_HomeCityDto _$HomeCityDtoFromJson(Map<String, dynamic> json) => _HomeCityDto(
  name: json['name'] as String,
  country: json['country'] as String,
  lat: (json['lat'] as num).toDouble(),
  lon: (json['lon'] as num).toDouble(),
  state: json['state'] as String?,
);

Map<String, dynamic> _$HomeCityDtoToJson(_HomeCityDto instance) =>
    <String, dynamic>{
      'name': instance.name,
      'country': instance.country,
      'lat': instance.lat,
      'lon': instance.lon,
      'state': instance.state,
    };
