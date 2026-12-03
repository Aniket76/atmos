// GENERATED CODE - DO NOT MODIFY BY HAND

// coverage:ignore-file

part of 'condition_dto.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_ConditionDto _$ConditionDtoFromJson(Map<String, dynamic> json) =>
    $checkedCreate('_ConditionDto', json, ($checkedConvert) {
      final val = _ConditionDto(
        id: $checkedConvert('id', (v) => (v as num).toInt()),
        icon: $checkedConvert('icon', (v) => v as String),
      );
      return val;
    });

Map<String, dynamic> _$ConditionDtoToJson(_ConditionDto instance) =>
    <String, dynamic>{'id': instance.id, 'icon': instance.icon};
