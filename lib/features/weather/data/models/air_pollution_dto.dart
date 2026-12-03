import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:weather_app/features/weather/data/models/air_pollution_item_dto.dart';

part 'air_pollution_dto.freezed.dart';
part 'air_pollution_dto.g.dart';

/// The `/data/2.5/air_pollution` response.
@freezed
abstract class AirPollutionDto with _$AirPollutionDto {
  /// Creates the DTO.
  const factory({
    @JsonKey(name: 'list') required List<AirPollutionItemDto> items,
  }) = _AirPollutionDto;

  /// Reads the JSON.
  factory fromJson(Map<String, Object?> json) =>
      _$AirPollutionDtoFromJson(json);
}
