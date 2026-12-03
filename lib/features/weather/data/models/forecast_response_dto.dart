import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:weather_app/features/weather/data/models/forecast_city_dto.dart';
import 'package:weather_app/features/weather/data/models/forecast_item_dto.dart';

part 'forecast_response_dto.freezed.dart';
part 'forecast_response_dto.g.dart';

/// The `/data/2.5/forecast` response.
@freezed
abstract class ForecastResponseDto with _$ForecastResponseDto {
  /// Creates the DTO.
  const factory({
    @JsonKey(name: 'list') required List<ForecastItemDto> items,
    required ForecastCityDto city,
  }) = _ForecastResponseDto;

  /// Reads the JSON.
  factory fromJson(Map<String, Object?> json) =>
      _$ForecastResponseDtoFromJson(json);
}
