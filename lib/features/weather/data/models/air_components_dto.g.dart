// GENERATED CODE - DO NOT MODIFY BY HAND

// coverage:ignore-file

part of 'air_components_dto.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_AirComponentsDto _$AirComponentsDtoFromJson(Map<String, dynamic> json) =>
    $checkedCreate('_AirComponentsDto', json, ($checkedConvert) {
      final val = _AirComponentsDto(
        pm25: $checkedConvert('pm2_5', (v) => (v as num).toDouble()),
        pm10: $checkedConvert('pm10', (v) => (v as num).toDouble()),
        o3: $checkedConvert('o3', (v) => (v as num).toDouble()),
        no2: $checkedConvert('no2', (v) => (v as num).toDouble()),
        so2: $checkedConvert('so2', (v) => (v as num).toDouble()),
        co: $checkedConvert('co', (v) => (v as num).toDouble()),
      );
      return val;
    }, fieldKeyMap: const {'pm25': 'pm2_5'});

Map<String, dynamic> _$AirComponentsDtoToJson(_AirComponentsDto instance) =>
    <String, dynamic>{
      'pm2_5': instance.pm25,
      'pm10': instance.pm10,
      'o3': instance.o3,
      'no2': instance.no2,
      'so2': instance.so2,
      'co': instance.co,
    };
