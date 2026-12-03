// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'current_sys_dto.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$CurrentSysDto {

 int get sunrise; int get sunset;
/// Create a copy of CurrentSysDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$CurrentSysDtoCopyWith<CurrentSysDto> get copyWith => _$CurrentSysDtoCopyWithImpl<CurrentSysDto>(this as CurrentSysDto, _$identity);

  /// Serializes this CurrentSysDto to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as CurrentSysDto;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is CurrentSysDto&&(identical(other.sunrise, _this.sunrise) || other.sunrise == _this.sunrise)&&(identical(other.sunset, _this.sunset) || other.sunset == _this.sunset));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as CurrentSysDto;
  return Object.hash(runtimeType,_this.sunrise,_this.sunset);
}

@override
String toString() {
  final _this = this as CurrentSysDto;
  return 'CurrentSysDto(sunrise: ${_this.sunrise}, sunset: ${_this.sunset})';
}


}

/// @nodoc
abstract mixin class $CurrentSysDtoCopyWith<$Res>  {
  factory $CurrentSysDtoCopyWith(CurrentSysDto value, $Res Function(CurrentSysDto) _then) = _$CurrentSysDtoCopyWithImpl;
@useResult
$Res call({
 int sunrise, int sunset
});




}
/// @nodoc
class _$CurrentSysDtoCopyWithImpl<$Res>
    implements $CurrentSysDtoCopyWith<$Res> {
  _$CurrentSysDtoCopyWithImpl(this._self, this._then);

  final CurrentSysDto _self;
  final $Res Function(CurrentSysDto) _then;

/// Create a copy of CurrentSysDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? sunrise = null,Object? sunset = null,}) {
  return _then(CurrentSysDto(
sunrise: null == sunrise ? _self.sunrise : sunrise // ignore: cast_nullable_to_non_nullable
as int,sunset: null == sunset ? _self.sunset : sunset // ignore: cast_nullable_to_non_nullable
as int,
  ));
}

}



/// @nodoc
@JsonSerializable()

class _CurrentSysDto implements CurrentSysDto {
  const _CurrentSysDto({required this.sunrise, required this.sunset});
  factory _CurrentSysDto.fromJson(Map<String, dynamic> json) => _$CurrentSysDtoFromJson(json);

@override final  int sunrise;
@override final  int sunset;

/// Create a copy of CurrentSysDto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$CurrentSysDtoCopyWith<_CurrentSysDto> get copyWith => __$CurrentSysDtoCopyWithImpl<_CurrentSysDto>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$CurrentSysDtoToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _CurrentSysDto&&(identical(other.sunrise, sunrise) || other.sunrise == sunrise)&&(identical(other.sunset, sunset) || other.sunset == sunset));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,sunrise,sunset);
}

@override
String toString() {
    return 'CurrentSysDto(sunrise: $sunrise, sunset: $sunset)';
}


}

/// @nodoc
abstract mixin class _$CurrentSysDtoCopyWith<$Res> implements $CurrentSysDtoCopyWith<$Res> {
  factory _$CurrentSysDtoCopyWith(_CurrentSysDto value, $Res Function(_CurrentSysDto) _then) = __$CurrentSysDtoCopyWithImpl;
@override @useResult
$Res call({
 int sunrise, int sunset
});




}
/// @nodoc
class __$CurrentSysDtoCopyWithImpl<$Res>
    implements _$CurrentSysDtoCopyWith<$Res> {
  __$CurrentSysDtoCopyWithImpl(this._self, this._then);

  final _CurrentSysDto _self;
  final $Res Function(_CurrentSysDto) _then;

/// Create a copy of CurrentSysDto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? sunrise = null,Object? sunset = null,}) {
  return _then(_CurrentSysDto(
sunrise: null == sunrise ? _self.sunrise : sunrise // ignore: cast_nullable_to_non_nullable
as int,sunset: null == sunset ? _self.sunset : sunset // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}

// dart format on
