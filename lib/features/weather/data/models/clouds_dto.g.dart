// GENERATED CODE - DO NOT MODIFY BY HAND

// coverage:ignore-file

part of 'clouds_dto.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_CloudsDto _$CloudsDtoFromJson(Map<String, dynamic> json) =>
    $checkedCreate('_CloudsDto', json, ($checkedConvert) {
      final val = _CloudsDto(
        all: $checkedConvert('all', (v) => (v as num).toInt()),
      );
      return val;
    });

Map<String, dynamic> _$CloudsDtoToJson(_CloudsDto instance) =>
    <String, dynamic>{'all': instance.all};
