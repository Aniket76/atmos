// GENERATED CODE - DO NOT MODIFY BY HAND

// coverage:ignore-file

part of 'air_main_dto.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_AirMainDto _$AirMainDtoFromJson(Map<String, dynamic> json) =>
    $checkedCreate('_AirMainDto', json, ($checkedConvert) {
      final val = _AirMainDto(
        aqi: $checkedConvert('aqi', (v) => (v as num).toInt()),
      );
      return val;
    });

Map<String, dynamic> _$AirMainDtoToJson(_AirMainDto instance) =>
    <String, dynamic>{'aqi': instance.aqi};
