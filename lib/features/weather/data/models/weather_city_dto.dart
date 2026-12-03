import 'package:freezed_annotation/freezed_annotation.dart';

part 'weather_city_dto.freezed.dart';
part 'weather_city_dto.g.dart';

/// The cached city, stored as `cityJson`. Weather data can't import the
/// location feature's DTO, so it has its own. **Never rename a field.**
@freezed
abstract class WeatherCityDto with _$WeatherCityDto {
  /// Creates the DTO.
  const factory({
    required String name,
    required String country,
    required double lat,
    required double lon,
    String? state,
  }) = _WeatherCityDto;

  /// Reads the JSON.
  factory fromJson(Map<String, Object?> json) => _$WeatherCityDtoFromJson(json);
}
