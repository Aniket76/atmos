// GENERATED CODE - DO NOT MODIFY BY HAND

// coverage:ignore-file

part of 'forecast_city_dto.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_ForecastCityDto _$ForecastCityDtoFromJson(Map<String, dynamic> json) =>
    $checkedCreate('_ForecastCityDto', json, ($checkedConvert) {
      final val = _ForecastCityDto(
        timezone: $checkedConvert('timezone', (v) => (v as num).toInt()),
      );
      return val;
    });

Map<String, dynamic> _$ForecastCityDtoToJson(_ForecastCityDto instance) =>
    <String, dynamic>{'timezone': instance.timezone};
