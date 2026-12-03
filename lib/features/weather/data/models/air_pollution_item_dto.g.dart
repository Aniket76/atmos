// GENERATED CODE - DO NOT MODIFY BY HAND

// coverage:ignore-file

part of 'air_pollution_item_dto.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_AirPollutionItemDto _$AirPollutionItemDtoFromJson(Map<String, dynamic> json) =>
    $checkedCreate('_AirPollutionItemDto', json, ($checkedConvert) {
      final val = _AirPollutionItemDto(
        main: $checkedConvert(
          'main',
          (v) => AirMainDto.fromJson(v as Map<String, dynamic>),
        ),
        components: $checkedConvert(
          'components',
          (v) => AirComponentsDto.fromJson(v as Map<String, dynamic>),
        ),
      );
      return val;
    });

Map<String, dynamic> _$AirPollutionItemDtoToJson(
  _AirPollutionItemDto instance,
) => <String, dynamic>{
  'main': instance.main.toJson(),
  'components': instance.components.toJson(),
};
