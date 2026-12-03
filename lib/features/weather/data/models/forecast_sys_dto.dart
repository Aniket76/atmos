import 'package:freezed_annotation/freezed_annotation.dart';

part 'forecast_sys_dto.freezed.dart';
part 'forecast_sys_dto.g.dart';

/// The `sys` block of a forecast entry: `pod` is `d` for day or `n` for night.
@freezed
abstract class ForecastSysDto with _$ForecastSysDto {
  /// Creates the DTO.
  const factory({required String pod}) = _ForecastSysDto;

  /// Reads the JSON.
  factory fromJson(Map<String, Object?> json) => _$ForecastSysDtoFromJson(json);
}
