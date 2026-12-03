import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:weather_app/features/weather/data/models/condition_dto.dart';
import 'package:weather_app/features/weather/data/models/forecast_sys_dto.dart';
import 'package:weather_app/features/weather/data/models/main_dto.dart';
import 'package:weather_app/features/weather/data/models/wind_dto.dart';

part 'forecast_item_dto.freezed.dart';
part 'forecast_item_dto.g.dart';

/// One 3-hour entry of the `/data/2.5/forecast` list.
@freezed
abstract class ForecastItemDto with _$ForecastItemDto {
  /// Creates the DTO.
  const factory({
    required int dt,
    required MainDto main,
    required List<ConditionDto> weather,
    required WindDto wind,
    required ForecastSysDto sys,
    double? pop,
  }) = _ForecastItemDto;

  /// Reads the JSON.
  factory fromJson(Map<String, Object?> json) =>
      _$ForecastItemDtoFromJson(json);
}
