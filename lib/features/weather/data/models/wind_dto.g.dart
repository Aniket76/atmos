// GENERATED CODE - DO NOT MODIFY BY HAND

// coverage:ignore-file

part of 'wind_dto.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_WindDto _$WindDtoFromJson(Map<String, dynamic> json) =>
    $checkedCreate('_WindDto', json, ($checkedConvert) {
      final val = _WindDto(
        speed: $checkedConvert('speed', (v) => (v as num).toDouble()),
        deg: $checkedConvert('deg', (v) => (v as num?)?.toInt()),
      );
      return val;
    });

Map<String, dynamic> _$WindDtoToJson(_WindDto instance) => <String, dynamic>{
  'speed': instance.speed,
  'deg': instance.deg,
};
