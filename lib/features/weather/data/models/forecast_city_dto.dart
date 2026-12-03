import 'package:freezed_annotation/freezed_annotation.dart';

part 'forecast_city_dto.freezed.dart';
part 'forecast_city_dto.g.dart';

/// The `city` block of the forecast response: only the time zone is read.
@freezed
abstract class ForecastCityDto with _$ForecastCityDto {
  /// Creates the DTO.
  const factory({required int timezone}) = _ForecastCityDto;

  /// Reads the JSON.
  factory fromJson(Map<String, Object?> json) =>
      _$ForecastCityDtoFromJson(json);
}
