import 'package:freezed_annotation/freezed_annotation.dart';

part 'air_components_dto.freezed.dart';
part 'air_components_dto.g.dart';

/// The pollutant concentrations in µg/m³.
@freezed
abstract class AirComponentsDto with _$AirComponentsDto {
  /// Creates the DTO.
  const factory({
    @JsonKey(name: 'pm2_5') required double pm25,
    required double pm10,
    required double o3,
    required double no2,
    required double so2,
    required double co,
  }) = _AirComponentsDto;

  /// Reads the JSON.
  factory fromJson(Map<String, Object?> json) =>
      _$AirComponentsDtoFromJson(json);
}
