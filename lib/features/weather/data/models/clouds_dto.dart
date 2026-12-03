import 'package:freezed_annotation/freezed_annotation.dart';

part 'clouds_dto.freezed.dart';
part 'clouds_dto.g.dart';

/// The `clouds` block.
@freezed
abstract class CloudsDto with _$CloudsDto {
  /// Creates the DTO.
  const factory({required int all}) = _CloudsDto;

  /// Reads the JSON.
  factory fromJson(Map<String, Object?> json) => _$CloudsDtoFromJson(json);
}
