// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'air_quality.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$AirQuality {

/// The index, 1 (good) to 5 (very poor). The mapper clamps it.
 int get aqi;/// Fine particles in µg/m³.
 double get pm25;/// Coarse particles in µg/m³.
 double get pm10;/// Ozone in µg/m³.
 double get o3;/// Nitrogen dioxide in µg/m³.
 double get no2;/// Sulphur dioxide in µg/m³.
 double get so2;/// Carbon monoxide in µg/m³.
 double get co;
/// Create a copy of AirQuality
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$AirQualityCopyWith<AirQuality> get copyWith => _$AirQualityCopyWithImpl<AirQuality>(this as AirQuality, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as AirQuality;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is AirQuality&&(identical(other.aqi, _this.aqi) || other.aqi == _this.aqi)&&(identical(other.pm25, _this.pm25) || other.pm25 == _this.pm25)&&(identical(other.pm10, _this.pm10) || other.pm10 == _this.pm10)&&(identical(other.o3, _this.o3) || other.o3 == _this.o3)&&(identical(other.no2, _this.no2) || other.no2 == _this.no2)&&(identical(other.so2, _this.so2) || other.so2 == _this.so2)&&(identical(other.co, _this.co) || other.co == _this.co));
}


@override
int get hashCode {
  final _this = this as AirQuality;
  return Object.hash(runtimeType,_this.aqi,_this.pm25,_this.pm10,_this.o3,_this.no2,_this.so2,_this.co);
}

@override
String toString() {
  final _this = this as AirQuality;
  return 'AirQuality(aqi: ${_this.aqi}, pm25: ${_this.pm25}, pm10: ${_this.pm10}, o3: ${_this.o3}, no2: ${_this.no2}, so2: ${_this.so2}, co: ${_this.co})';
}


}

/// @nodoc
abstract mixin class $AirQualityCopyWith<$Res>  {
  factory $AirQualityCopyWith(AirQuality value, $Res Function(AirQuality) _then) = _$AirQualityCopyWithImpl;
@useResult
$Res call({
 int aqi, double pm25, double pm10, double o3, double no2, double so2, double co
});




}
/// @nodoc
class _$AirQualityCopyWithImpl<$Res>
    implements $AirQualityCopyWith<$Res> {
  _$AirQualityCopyWithImpl(this._self, this._then);

  final AirQuality _self;
  final $Res Function(AirQuality) _then;

/// Create a copy of AirQuality
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? aqi = null,Object? pm25 = null,Object? pm10 = null,Object? o3 = null,Object? no2 = null,Object? so2 = null,Object? co = null,}) {
  return _then(AirQuality(
aqi: null == aqi ? _self.aqi : aqi // ignore: cast_nullable_to_non_nullable
as int,pm25: null == pm25 ? _self.pm25 : pm25 // ignore: cast_nullable_to_non_nullable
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


class _AirQuality implements AirQuality {
  const _AirQuality({required this.aqi, required this.pm25, required this.pm10, required this.o3, required this.no2, required this.so2, required this.co});
  

/// The index, 1 (good) to 5 (very poor). The mapper clamps it.
@override final  int aqi;
/// Fine particles in µg/m³.
@override final  double pm25;
/// Coarse particles in µg/m³.
@override final  double pm10;
/// Ozone in µg/m³.
@override final  double o3;
/// Nitrogen dioxide in µg/m³.
@override final  double no2;
/// Sulphur dioxide in µg/m³.
@override final  double so2;
/// Carbon monoxide in µg/m³.
@override final  double co;

/// Create a copy of AirQuality
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$AirQualityCopyWith<_AirQuality> get copyWith => __$AirQualityCopyWithImpl<_AirQuality>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _AirQuality&&(identical(other.aqi, aqi) || other.aqi == aqi)&&(identical(other.pm25, pm25) || other.pm25 == pm25)&&(identical(other.pm10, pm10) || other.pm10 == pm10)&&(identical(other.o3, o3) || other.o3 == o3)&&(identical(other.no2, no2) || other.no2 == no2)&&(identical(other.so2, so2) || other.so2 == so2)&&(identical(other.co, co) || other.co == co));
}


@override
int get hashCode {
    return Object.hash(runtimeType,aqi,pm25,pm10,o3,no2,so2,co);
}

@override
String toString() {
    return 'AirQuality(aqi: $aqi, pm25: $pm25, pm10: $pm10, o3: $o3, no2: $no2, so2: $so2, co: $co)';
}


}

/// @nodoc
abstract mixin class _$AirQualityCopyWith<$Res> implements $AirQualityCopyWith<$Res> {
  factory _$AirQualityCopyWith(_AirQuality value, $Res Function(_AirQuality) _then) = __$AirQualityCopyWithImpl;
@override @useResult
$Res call({
 int aqi, double pm25, double pm10, double o3, double no2, double so2, double co
});




}
/// @nodoc
class __$AirQualityCopyWithImpl<$Res>
    implements _$AirQualityCopyWith<$Res> {
  __$AirQualityCopyWithImpl(this._self, this._then);

  final _AirQuality _self;
  final $Res Function(_AirQuality) _then;

/// Create a copy of AirQuality
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? aqi = null,Object? pm25 = null,Object? pm10 = null,Object? o3 = null,Object? no2 = null,Object? so2 = null,Object? co = null,}) {
  return _then(_AirQuality(
aqi: null == aqi ? _self.aqi : aqi // ignore: cast_nullable_to_non_nullable
as int,pm25: null == pm25 ? _self.pm25 : pm25 // ignore: cast_nullable_to_non_nullable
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
