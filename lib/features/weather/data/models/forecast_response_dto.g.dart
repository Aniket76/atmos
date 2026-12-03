// GENERATED CODE - DO NOT MODIFY BY HAND

// coverage:ignore-file

part of 'forecast_response_dto.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_ForecastResponseDto _$ForecastResponseDtoFromJson(Map<String, dynamic> json) =>
    $checkedCreate('_ForecastResponseDto', json, ($checkedConvert) {
      final val = _ForecastResponseDto(
        items: $checkedConvert(
          'list',
          (v) => (v as List<dynamic>)
              .map((e) => ForecastItemDto.fromJson(e as Map<String, dynamic>))
              .toList(),
        ),
        city: $checkedConvert(
          'city',
          (v) => ForecastCityDto.fromJson(v as Map<String, dynamic>),
        ),
      );
      return val;
    }, fieldKeyMap: const {'items': 'list'});

Map<String, dynamic> _$ForecastResponseDtoToJson(
  _ForecastResponseDto instance,
) => <String, dynamic>{
  'list': instance.items.map((e) => e.toJson()).toList(),
  'city': instance.city.toJson(),
};
