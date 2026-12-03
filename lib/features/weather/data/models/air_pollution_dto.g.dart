// GENERATED CODE - DO NOT MODIFY BY HAND

// coverage:ignore-file

part of 'air_pollution_dto.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_AirPollutionDto _$AirPollutionDtoFromJson(Map<String, dynamic> json) =>
    $checkedCreate('_AirPollutionDto', json, ($checkedConvert) {
      final val = _AirPollutionDto(
        items: $checkedConvert(
          'list',
          (v) => (v as List<dynamic>)
              .map(
                (e) => AirPollutionItemDto.fromJson(e as Map<String, dynamic>),
              )
              .toList(),
        ),
      );
      return val;
    }, fieldKeyMap: const {'items': 'list'});

Map<String, dynamic> _$AirPollutionDtoToJson(_AirPollutionDto instance) =>
    <String, dynamic>{'list': instance.items.map((e) => e.toJson()).toList()};
