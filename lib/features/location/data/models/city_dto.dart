import 'package:freezed_annotation/freezed_annotation.dart';

part 'city_dto.freezed.dart';
part 'city_dto.g.dart';

/// One place from OpenWeather's geocoding API. `local_names` is ignored:
/// names stay as the API returns them in both languages.
@freezed
abstract class CityDto with _$CityDto {
  /// Creates the DTO.
  const factory({
    required String name,
    required String country,
    required double lat,
    required double lon,
    String? state,
  }) = _CityDto;

  /// Reads the JSON.
  factory fromJson(Map<String, Object?> json) => _$CityDtoFromJson(json);
}
