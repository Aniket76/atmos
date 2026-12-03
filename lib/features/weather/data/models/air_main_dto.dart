import 'package:freezed_annotation/freezed_annotation.dart';

part 'air_main_dto.freezed.dart';
part 'air_main_dto.g.dart';

/// The `main` block of an air pollution entry: the 1–5 index.
@freezed
abstract class AirMainDto with _$AirMainDto {
  /// Creates the DTO.
  const factory({required int aqi}) = _AirMainDto;

  /// Reads the JSON.
  factory fromJson(Map<String, Object?> json) => _$AirMainDtoFromJson(json);
}
