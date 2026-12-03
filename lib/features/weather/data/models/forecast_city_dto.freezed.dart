// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'forecast_city_dto.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$ForecastCityDto {

 int get timezone;
/// Create a copy of ForecastCityDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ForecastCityDtoCopyWith<ForecastCityDto> get copyWith => _$ForecastCityDtoCopyWithImpl<ForecastCityDto>(this as ForecastCityDto, _$identity);

  /// Serializes this ForecastCityDto to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as ForecastCityDto;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ForecastCityDto&&(identical(other.timezone, _this.timezone) || other.timezone == _this.timezone));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as ForecastCityDto;
  return Object.hash(runtimeType,_this.timezone);
}

@override
String toString() {
  final _this = this as ForecastCityDto;
  return 'ForecastCityDto(timezone: ${_this.timezone})';
}


}

/// @nodoc
abstract mixin class $ForecastCityDtoCopyWith<$Res>  {
  factory $ForecastCityDtoCopyWith(ForecastCityDto value, $Res Function(ForecastCityDto) _then) = _$ForecastCityDtoCopyWithImpl;
@useResult
$Res call({
 int timezone
});




}
/// @nodoc
class _$ForecastCityDtoCopyWithImpl<$Res>
    implements $ForecastCityDtoCopyWith<$Res> {
  _$ForecastCityDtoCopyWithImpl(this._self, this._then);

  final ForecastCityDto _self;
  final $Res Function(ForecastCityDto) _then;

/// Create a copy of ForecastCityDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? timezone = null,}) {
  return _then(ForecastCityDto(
timezone: null == timezone ? _self.timezone : timezone // ignore: cast_nullable_to_non_nullable
as int,
  ));
}

}



/// @nodoc
@JsonSerializable()

class _ForecastCityDto implements ForecastCityDto {
  const _ForecastCityDto({required this.timezone});
  factory _ForecastCityDto.fromJson(Map<String, dynamic> json) => _$ForecastCityDtoFromJson(json);

@override final  int timezone;

/// Create a copy of ForecastCityDto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ForecastCityDtoCopyWith<_ForecastCityDto> get copyWith => __$ForecastCityDtoCopyWithImpl<_ForecastCityDto>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$ForecastCityDtoToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ForecastCityDto&&(identical(other.timezone, timezone) || other.timezone == timezone));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,timezone);
}

@override
String toString() {
    return 'ForecastCityDto(timezone: $timezone)';
}


}

/// @nodoc
abstract mixin class _$ForecastCityDtoCopyWith<$Res> implements $ForecastCityDtoCopyWith<$Res> {
  factory _$ForecastCityDtoCopyWith(_ForecastCityDto value, $Res Function(_ForecastCityDto) _then) = __$ForecastCityDtoCopyWithImpl;
@override @useResult
$Res call({
 int timezone
});




}
/// @nodoc
class __$ForecastCityDtoCopyWithImpl<$Res>
    implements _$ForecastCityDtoCopyWith<$Res> {
  __$ForecastCityDtoCopyWithImpl(this._self, this._then);

  final _ForecastCityDto _self;
  final $Res Function(_ForecastCityDto) _then;

/// Create a copy of ForecastCityDto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? timezone = null,}) {
  return _then(_ForecastCityDto(
timezone: null == timezone ? _self.timezone : timezone // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}

// dart format on
