// GENERATED CODE - DO NOT MODIFY BY HAND

// coverage:ignore-file

part of 'forecast_item_dto.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_ForecastItemDto _$ForecastItemDtoFromJson(Map<String, dynamic> json) =>
    $checkedCreate('_ForecastItemDto', json, ($checkedConvert) {
      final val = _ForecastItemDto(
        dt: $checkedConvert('dt', (v) => (v as num).toInt()),
        main: $checkedConvert(
          'main',
          (v) => MainDto.fromJson(v as Map<String, dynamic>),
        ),
        weather: $checkedConvert(
          'weather',
          (v) => (v as List<dynamic>)
              .map((e) => ConditionDto.fromJson(e as Map<String, dynamic>))
              .toList(),
        ),
        wind: $checkedConvert(
          'wind',
          (v) => WindDto.fromJson(v as Map<String, dynamic>),
        ),
        sys: $checkedConvert(
          'sys',
          (v) => ForecastSysDto.fromJson(v as Map<String, dynamic>),
        ),
        pop: $checkedConvert('pop', (v) => (v as num?)?.toDouble()),
      );
      return val;
    });

Map<String, dynamic> _$ForecastItemDtoToJson(_ForecastItemDto instance) =>
    <String, dynamic>{
      'dt': instance.dt,
      'main': instance.main.toJson(),
      'weather': instance.weather.map((e) => e.toJson()).toList(),
      'wind': instance.wind.toJson(),
      'sys': instance.sys.toJson(),
      'pop': instance.pop,
    };
