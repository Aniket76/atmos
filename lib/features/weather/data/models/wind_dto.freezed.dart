// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'wind_dto.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$WindDto {

 double get speed; int? get deg;
/// Create a copy of WindDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$WindDtoCopyWith<WindDto> get copyWith => _$WindDtoCopyWithImpl<WindDto>(this as WindDto, _$identity);

  /// Serializes this WindDto to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as WindDto;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is WindDto&&(identical(other.speed, _this.speed) || other.speed == _this.speed)&&(identical(other.deg, _this.deg) || other.deg == _this.deg));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as WindDto;
  return Object.hash(runtimeType,_this.speed,_this.deg);
}

@override
String toString() {
  final _this = this as WindDto;
  return 'WindDto(speed: ${_this.speed}, deg: ${_this.deg})';
}


}

/// @nodoc
abstract mixin class $WindDtoCopyWith<$Res>  {
  factory $WindDtoCopyWith(WindDto value, $Res Function(WindDto) _then) = _$WindDtoCopyWithImpl;
@useResult
$Res call({
 double speed, int? deg
});




}
/// @nodoc
class _$WindDtoCopyWithImpl<$Res>
    implements $WindDtoCopyWith<$Res> {
  _$WindDtoCopyWithImpl(this._self, this._then);

  final WindDto _self;
  final $Res Function(WindDto) _then;

/// Create a copy of WindDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? speed = null,Object? deg = freezed,}) {
  return _then(WindDto(
speed: null == speed ? _self.speed : speed // ignore: cast_nullable_to_non_nullable
as double,deg: freezed == deg ? _self.deg : deg // ignore: cast_nullable_to_non_nullable
as int?,
  ));
}

}



/// @nodoc
@JsonSerializable()

class _WindDto implements WindDto {
  const _WindDto({required this.speed, this.deg});
  factory _WindDto.fromJson(Map<String, dynamic> json) => _$WindDtoFromJson(json);

@override final  double speed;
@override final  int? deg;

/// Create a copy of WindDto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$WindDtoCopyWith<_WindDto> get copyWith => __$WindDtoCopyWithImpl<_WindDto>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$WindDtoToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _WindDto&&(identical(other.speed, speed) || other.speed == speed)&&(identical(other.deg, deg) || other.deg == deg));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,speed,deg);
}

@override
String toString() {
    return 'WindDto(speed: $speed, deg: $deg)';
}


}

/// @nodoc
abstract mixin class _$WindDtoCopyWith<$Res> implements $WindDtoCopyWith<$Res> {
  factory _$WindDtoCopyWith(_WindDto value, $Res Function(_WindDto) _then) = __$WindDtoCopyWithImpl;
@override @useResult
$Res call({
 double speed, int? deg
});




}
/// @nodoc
class __$WindDtoCopyWithImpl<$Res>
    implements _$WindDtoCopyWith<$Res> {
  __$WindDtoCopyWithImpl(this._self, this._then);

  final _WindDto _self;
  final $Res Function(_WindDto) _then;

/// Create a copy of WindDto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? speed = null,Object? deg = freezed,}) {
  return _then(_WindDto(
speed: null == speed ? _self.speed : speed // ignore: cast_nullable_to_non_nullable
as double,deg: freezed == deg ? _self.deg : deg // ignore: cast_nullable_to_non_nullable
as int?,
  ));
}


}

// dart format on
