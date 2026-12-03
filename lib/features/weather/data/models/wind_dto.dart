import 'package:freezed_annotation/freezed_annotation.dart';

part 'wind_dto.freezed.dart';
part 'wind_dto.g.dart';

/// The `wind` block. Speed is in m/s; the direction is missing in calm air.
@freezed
abstract class WindDto with _$WindDto {
  /// Creates the DTO.
  const factory({required double speed, int? deg}) = _WindDto;

  /// Reads the JSON.
  factory fromJson(Map<String, Object?> json) => _$WindDtoFromJson(json);
}
