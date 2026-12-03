// GENERATED CODE - DO NOT MODIFY BY HAND

// coverage:ignore-file

part of 'main_dto.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_MainDto _$MainDtoFromJson(Map<String, dynamic> json) => $checkedCreate(
  '_MainDto',
  json,
  ($checkedConvert) {
    final val = _MainDto(
      temp: $checkedConvert('temp', (v) => (v as num).toDouble()),
      feelsLike: $checkedConvert('feels_like', (v) => (v as num).toDouble()),
      tempMin: $checkedConvert('temp_min', (v) => (v as num).toDouble()),
      tempMax: $checkedConvert('temp_max', (v) => (v as num).toDouble()),
      pressure: $checkedConvert('pressure', (v) => (v as num).toInt()),
      humidity: $checkedConvert('humidity', (v) => (v as num).toInt()),
    );
    return val;
  },
  fieldKeyMap: const {
    'feelsLike': 'feels_like',
    'tempMin': 'temp_min',
    'tempMax': 'temp_max',
  },
);

Map<String, dynamic> _$MainDtoToJson(_MainDto instance) => <String, dynamic>{
  'temp': instance.temp,
  'feels_like': instance.feelsLike,
  'temp_min': instance.tempMin,
  'temp_max': instance.tempMax,
  'pressure': instance.pressure,
  'humidity': instance.humidity,
};
