// GENERATED CODE - DO NOT MODIFY BY HAND

// coverage:ignore-file

part of 'forecast_sys_dto.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_ForecastSysDto _$ForecastSysDtoFromJson(Map<String, dynamic> json) =>
    $checkedCreate('_ForecastSysDto', json, ($checkedConvert) {
      final val = _ForecastSysDto(
        pod: $checkedConvert('pod', (v) => v as String),
      );
      return val;
    });

Map<String, dynamic> _$ForecastSysDtoToJson(_ForecastSysDto instance) =>
    <String, dynamic>{'pod': instance.pod};
