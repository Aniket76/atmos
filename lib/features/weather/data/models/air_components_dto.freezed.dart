// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'air_components_dto.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$AirComponentsDto {

@JsonKey(name: 'pm2_5') double get pm25; double get pm10; double get o3; double get no2; double get so2; double get co;
/// Create a copy of AirComponentsDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$AirComponentsDtoCopyWith<AirComponentsDto> get copyWith => _$AirComponentsDtoCopyWithImpl<AirComponentsDto>(this as AirComponentsDto, _$identity);

  /// Serializes this AirComponentsDto to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as AirComponentsDto;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is AirComponentsDto&&(identical(other.pm25, _this.pm25) || other.pm25 == _this.pm25)&&(identical(other.pm10, _this.pm10) || other.pm10 == _this.pm10)&&(identical(other.o3, _this.o3) || other.o3 == _this.o3)&&(identical(other.no2, _this.no2) || other.no2 == _this.no2)&&(identical(other.so2, _this.so2) || other.so2 == _this.so2)&&(identical(other.co, _this.co) || other.co == _this.co));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as AirComponentsDto;
  return Object.hash(runtimeType,_this.pm25,_this.pm10,_this.o3,_this.no2,_this.so2,_this.co);
}

@override
String toString() {
  final _this = this as AirComponentsDto;
  return 'AirComponentsDto(pm25: ${_this.pm25}, pm10: ${_this.pm10}, o3: ${_this.o3}, no2: ${_this.no2}, so2: ${_this.so2}, co: ${_this.co})';
}


}

/// @nodoc
abstract mixin class $AirComponentsDtoCopyWith<$Res>  {
  factory $AirComponentsDtoCopyWith(AirComponentsDto value, $Res Function(AirComponentsDto) _then) = _$AirComponentsDtoCopyWithImpl;
@useResult
$Res call({
@JsonKey(name: 'pm2_5') double pm25, double pm10, double o3, double no2, double so2, double co
});




}
/// @nodoc
class _$AirComponentsDtoCopyWithImpl<$Res>
    implements $AirComponentsDtoCopyWith<$Res> {
  _$AirComponentsDtoCopyWithImpl(this._self, this._then);

  final AirComponentsDto _self;
  final $Res Function(AirComponentsDto) _then;

/// Create a copy of AirComponentsDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? pm25 = null,Object? pm10 = null,Object? o3 = null,Object? no2 = null,Object? so2 = null,Object? co = null,}) {
  return _then(AirComponentsDto(
pm25: null == pm25 ? _self.pm25 : pm25 // ignore: cast_nullable_to_non_nullable
as double,pm10: null == pm10 ? _self.pm10 : pm10 // ignore: cast_nullable_to_non_nullable
as double,o3: null == o3 ? _self.o3 : o3 // ignore: cast_nullable_to_non_nullable
as double,no2: null == no2 ? _self.no2 : no2 // ignore: cast_nullable_to_non_nullable
as double,so2: null == so2 ? _self.so2 : so2 // ignore: cast_nullable_to_non_nullable
as double,co: null == co ? _self.co : co // ignore: cast_nullable_to_non_nullable
as double,
  ));
}

}



/// @nodoc
@JsonSerializable()

class _AirComponentsDto implements AirComponentsDto {
  const _AirComponentsDto({@JsonKey(name: 'pm2_5') required this.pm25, required this.pm10, required this.o3, required this.no2, required this.so2, required this.co});
  factory _AirComponentsDto.fromJson(Map<String, dynamic> json) => _$AirComponentsDtoFromJson(json);

@override@JsonKey(name: 'pm2_5') final  double pm25;
@override final  double pm10;
@override final  double o3;
@override final  double no2;
@override final  double so2;
@override final  double co;

/// Create a copy of AirComponentsDto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$AirComponentsDtoCopyWith<_AirComponentsDto> get copyWith => __$AirComponentsDtoCopyWithImpl<_AirComponentsDto>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$AirComponentsDtoToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _AirComponentsDto&&(identical(other.pm25, pm25) || other.pm25 == pm25)&&(identical(other.pm10, pm10) || other.pm10 == pm10)&&(identical(other.o3, o3) || other.o3 == o3)&&(identical(other.no2, no2) || other.no2 == no2)&&(identical(other.so2, so2) || other.so2 == so2)&&(identical(other.co, co) || other.co == co));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,pm25,pm10,o3,no2,so2,co);
}

@override
String toString() {
    return 'AirComponentsDto(pm25: $pm25, pm10: $pm10, o3: $o3, no2: $no2, so2: $so2, co: $co)';
}


}

/// @nodoc
abstract mixin class _$AirComponentsDtoCopyWith<$Res> implements $AirComponentsDtoCopyWith<$Res> {
  factory _$AirComponentsDtoCopyWith(_AirComponentsDto value, $Res Function(_AirComponentsDto) _then) = __$AirComponentsDtoCopyWithImpl;
@override @useResult
$Res call({
@JsonKey(name: 'pm2_5') double pm25, double pm10, double o3, double no2, double so2, double co
});




}
/// @nodoc
class __$AirComponentsDtoCopyWithImpl<$Res>
    implements _$AirComponentsDtoCopyWith<$Res> {
  __$AirComponentsDtoCopyWithImpl(this._self, this._then);

  final _AirComponentsDto _self;
  final $Res Function(_AirComponentsDto) _then;

/// Create a copy of AirComponentsDto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? pm25 = null,Object? pm10 = null,Object? o3 = null,Object? no2 = null,Object? so2 = null,Object? co = null,}) {
  return _then(_AirComponentsDto(
pm25: null == pm25 ? _self.pm25 : pm25 // ignore: cast_nullable_to_non_nullable
as double,pm10: null == pm10 ? _self.pm10 : pm10 // ignore: cast_nullable_to_non_nullable
as double,o3: null == o3 ? _self.o3 : o3 // ignore: cast_nullable_to_non_nullable
as double,no2: null == no2 ? _self.no2 : no2 // ignore: cast_nullable_to_non_nullable
as double,so2: null == so2 ? _self.so2 : so2 // ignore: cast_nullable_to_non_nullable
as double,co: null == co ? _self.co : co // ignore: cast_nullable_to_non_nullable
as double,
  ));
}


}

// dart format on
