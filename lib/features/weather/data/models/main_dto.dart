import 'package:freezed_annotation/freezed_annotation.dart';

part 'main_dto.freezed.dart';
part 'main_dto.g.dart';

/// The `main` block of a current or forecast entry. °C and hPa.
@freezed
abstract class MainDto with _$MainDto {
  /// Creates the DTO.
  const factory({
    required double temp,
    @JsonKey(name: 'feels_like') required double feelsLike,
    @JsonKey(name: 'temp_min') required double tempMin,
    @JsonKey(name: 'temp_max') required double tempMax,
    required int pressure,
    required int humidity,
  }) = _MainDto;

  /// Reads the JSON.
  factory fromJson(Map<String, Object?> json) => _$MainDtoFromJson(json);
}
