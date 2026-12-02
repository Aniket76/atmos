import 'package:freezed_annotation/freezed_annotation.dart';

part 'home_city_dto.freezed.dart';
part 'home_city_dto.g.dart';

/// The home city as stored in SharedPreferences, under `homeCity`.
///
/// Settings data can't import the location feature's data layer, so it has
/// its own DTO. The field names are the stored JSON keys: **never rename a
/// field**, or saved home cities stop loading.
@freezed
abstract class HomeCityDto with _$HomeCityDto {
  /// Creates the stored form of a city.
  const factory({
    required String name,
    required String country,
    required double lat,
    required double lon,
    String? state,
  }) = _HomeCityDto;

  /// Reads the stored JSON.
  factory fromJson(Map<String, Object?> json) => _$HomeCityDtoFromJson(json);
}
