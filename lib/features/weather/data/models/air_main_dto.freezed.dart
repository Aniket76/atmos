// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'air_main_dto.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$AirMainDto {

 int get aqi;
/// Create a copy of AirMainDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$AirMainDtoCopyWith<AirMainDto> get copyWith => _$AirMainDtoCopyWithImpl<AirMainDto>(this as AirMainDto, _$identity);

  /// Serializes this AirMainDto to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as AirMainDto;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is AirMainDto&&(identical(other.aqi, _this.aqi) || other.aqi == _this.aqi));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as AirMainDto;
  return Object.hash(runtimeType,_this.aqi);
}

@override
String toString() {
  final _this = this as AirMainDto;
  return 'AirMainDto(aqi: ${_this.aqi})';
}


}

/// @nodoc
abstract mixin class $AirMainDtoCopyWith<$Res>  {
  factory $AirMainDtoCopyWith(AirMainDto value, $Res Function(AirMainDto) _then) = _$AirMainDtoCopyWithImpl;
@useResult
$Res call({
 int aqi
});




}
/// @nodoc
class _$AirMainDtoCopyWithImpl<$Res>
    implements $AirMainDtoCopyWith<$Res> {
  _$AirMainDtoCopyWithImpl(this._self, this._then);

  final AirMainDto _self;
  final $Res Function(AirMainDto) _then;

/// Create a copy of AirMainDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? aqi = null,}) {
  return _then(AirMainDto(
aqi: null == aqi ? _self.aqi : aqi // ignore: cast_nullable_to_non_nullable
as int,
  ));
}

}



/// @nodoc
@JsonSerializable()

class _AirMainDto implements AirMainDto {
  const _AirMainDto({required this.aqi});
  factory _AirMainDto.fromJson(Map<String, dynamic> json) => _$AirMainDtoFromJson(json);

@override final  int aqi;

/// Create a copy of AirMainDto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$AirMainDtoCopyWith<_AirMainDto> get copyWith => __$AirMainDtoCopyWithImpl<_AirMainDto>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$AirMainDtoToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _AirMainDto&&(identical(other.aqi, aqi) || other.aqi == aqi));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,aqi);
}

@override
String toString() {
    return 'AirMainDto(aqi: $aqi)';
}


}

/// @nodoc
abstract mixin class _$AirMainDtoCopyWith<$Res> implements $AirMainDtoCopyWith<$Res> {
  factory _$AirMainDtoCopyWith(_AirMainDto value, $Res Function(_AirMainDto) _then) = __$AirMainDtoCopyWithImpl;
@override @useResult
$Res call({
 int aqi
});




}
/// @nodoc
class __$AirMainDtoCopyWithImpl<$Res>
    implements _$AirMainDtoCopyWith<$Res> {
  __$AirMainDtoCopyWithImpl(this._self, this._then);

  final _AirMainDto _self;
  final $Res Function(_AirMainDto) _then;

/// Create a copy of AirMainDto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? aqi = null,}) {
  return _then(_AirMainDto(
aqi: null == aqi ? _self.aqi : aqi // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}

// dart format on
