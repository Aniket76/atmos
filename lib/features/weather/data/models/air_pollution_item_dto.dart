import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:weather_app/features/weather/data/models/air_components_dto.dart';
import 'package:weather_app/features/weather/data/models/air_main_dto.dart';

part 'air_pollution_item_dto.freezed.dart';
part 'air_pollution_item_dto.g.dart';

/// One entry of the air pollution list.
@freezed
abstract class AirPollutionItemDto with _$AirPollutionItemDto {
  /// Creates the DTO.
  const factory({
    required AirMainDto main,
    required AirComponentsDto components,
  }) = _AirPollutionItemDto;

  /// Reads the JSON.
  factory fromJson(Map<String, Object?> json) =>
      _$AirPollutionItemDtoFromJson(json);
}
