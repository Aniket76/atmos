import 'package:freezed_annotation/freezed_annotation.dart';

part 'current_sys_dto.freezed.dart';
part 'current_sys_dto.g.dart';

/// The `sys` block of current weather: sunrise and sunset in unix seconds.
@freezed
abstract class CurrentSysDto with _$CurrentSysDto {
  /// Creates the DTO.
  const factory({required int sunrise, required int sunset}) = _CurrentSysDto;

  /// Reads the JSON.
  factory fromJson(Map<String, Object?> json) => _$CurrentSysDtoFromJson(json);
}
