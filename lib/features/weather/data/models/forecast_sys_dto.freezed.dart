// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'forecast_sys_dto.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$ForecastSysDto {

 String get pod;
/// Create a copy of ForecastSysDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ForecastSysDtoCopyWith<ForecastSysDto> get copyWith => _$ForecastSysDtoCopyWithImpl<ForecastSysDto>(this as ForecastSysDto, _$identity);

  /// Serializes this ForecastSysDto to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as ForecastSysDto;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ForecastSysDto&&(identical(other.pod, _this.pod) || other.pod == _this.pod));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as ForecastSysDto;
  return Object.hash(runtimeType,_this.pod);
}

@override
String toString() {
  final _this = this as ForecastSysDto;
  return 'ForecastSysDto(pod: ${_this.pod})';
}


}

/// @nodoc
abstract mixin class $ForecastSysDtoCopyWith<$Res>  {
  factory $ForecastSysDtoCopyWith(ForecastSysDto value, $Res Function(ForecastSysDto) _then) = _$ForecastSysDtoCopyWithImpl;
@useResult
$Res call({
 String pod
});




}
/// @nodoc
class _$ForecastSysDtoCopyWithImpl<$Res>
    implements $ForecastSysDtoCopyWith<$Res> {
  _$ForecastSysDtoCopyWithImpl(this._self, this._then);

  final ForecastSysDto _self;
  final $Res Function(ForecastSysDto) _then;

/// Create a copy of ForecastSysDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? pod = null,}) {
  return _then(ForecastSysDto(
pod: null == pod ? _self.pod : pod // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}



/// @nodoc
@JsonSerializable()

class _ForecastSysDto implements ForecastSysDto {
  const _ForecastSysDto({required this.pod});
  factory _ForecastSysDto.fromJson(Map<String, dynamic> json) => _$ForecastSysDtoFromJson(json);

@override final  String pod;

/// Create a copy of ForecastSysDto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ForecastSysDtoCopyWith<_ForecastSysDto> get copyWith => __$ForecastSysDtoCopyWithImpl<_ForecastSysDto>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$ForecastSysDtoToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ForecastSysDto&&(identical(other.pod, pod) || other.pod == pod));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,pod);
}

@override
String toString() {
    return 'ForecastSysDto(pod: $pod)';
}


}

/// @nodoc
abstract mixin class _$ForecastSysDtoCopyWith<$Res> implements $ForecastSysDtoCopyWith<$Res> {
  factory _$ForecastSysDtoCopyWith(_ForecastSysDto value, $Res Function(_ForecastSysDto) _then) = __$ForecastSysDtoCopyWithImpl;
@override @useResult
$Res call({
 String pod
});




}
/// @nodoc
class __$ForecastSysDtoCopyWithImpl<$Res>
    implements _$ForecastSysDtoCopyWith<$Res> {
  __$ForecastSysDtoCopyWithImpl(this._self, this._then);

  final _ForecastSysDto _self;
  final $Res Function(_ForecastSysDto) _then;

/// Create a copy of ForecastSysDto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? pod = null,}) {
  return _then(_ForecastSysDto(
pod: null == pod ? _self.pod : pod // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

// dart format on
