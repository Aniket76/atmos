import 'package:freezed_annotation/freezed_annotation.dart';

part 'condition_dto.freezed.dart';
part 'condition_dto.g.dart';

/// One entry of OpenWeather's `weather` array: the condition code and icon.
@freezed
abstract class ConditionDto with _$ConditionDto {
  /// Creates the DTO.
  const factory({required int id, required String icon}) = _ConditionDto;

  /// Reads the JSON.
  factory fromJson(Map<String, Object?> json) => _$ConditionDtoFromJson(json);
}
