// GENERATED CODE - DO NOT MODIFY BY HAND

// coverage:ignore-file

part of 'current_sys_dto.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_CurrentSysDto _$CurrentSysDtoFromJson(Map<String, dynamic> json) =>
    $checkedCreate('_CurrentSysDto', json, ($checkedConvert) {
      final val = _CurrentSysDto(
        sunrise: $checkedConvert('sunrise', (v) => (v as num).toInt()),
        sunset: $checkedConvert('sunset', (v) => (v as num).toInt()),
      );
      return val;
    });

Map<String, dynamic> _$CurrentSysDtoToJson(_CurrentSysDto instance) =>
    <String, dynamic>{'sunrise': instance.sunrise, 'sunset': instance.sunset};
