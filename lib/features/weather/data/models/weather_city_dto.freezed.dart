// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'weather_city_dto.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$WeatherCityDto {

 String get name; String get country; double get lat; double get lon; String? get state;
/// Create a copy of WeatherCityDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$WeatherCityDtoCopyWith<WeatherCityDto> get copyWith => _$WeatherCityDtoCopyWithImpl<WeatherCityDto>(this as WeatherCityDto, _$identity);

  /// Serializes this WeatherCityDto to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as WeatherCityDto;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is WeatherCityDto&&(identical(other.name, _this.name) || other.name == _this.name)&&(identical(other.country, _this.country) || other.country == _this.country)&&(identical(other.lat, _this.lat) || other.lat == _this.lat)&&(identical(other.lon, _this.lon) || other.lon == _this.lon)&&(identical(other.state, _this.state) || other.state == _this.state));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as WeatherCityDto;
  return Object.hash(runtimeType,_this.name,_this.country,_this.lat,_this.lon,_this.state);
}

@override
String toString() {
  final _this = this as WeatherCityDto;
  return 'WeatherCityDto(name: ${_this.name}, country: ${_this.country}, lat: ${_this.lat}, lon: ${_this.lon}, state: ${_this.state})';
}


}

/// @nodoc
abstract mixin class $WeatherCityDtoCopyWith<$Res>  {
  factory $WeatherCityDtoCopyWith(WeatherCityDto value, $Res Function(WeatherCityDto) _then) = _$WeatherCityDtoCopyWithImpl;
@useResult
$Res call({
 String name, String country, double lat, double lon, String? state
});




}
/// @nodoc
class _$WeatherCityDtoCopyWithImpl<$Res>
    implements $WeatherCityDtoCopyWith<$Res> {
  _$WeatherCityDtoCopyWithImpl(this._self, this._then);

  final WeatherCityDto _self;
  final $Res Function(WeatherCityDto) _then;

/// Create a copy of WeatherCityDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? name = null,Object? country = null,Object? lat = null,Object? lon = null,Object? state = freezed,}) {
  return _then(WeatherCityDto(
name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,country: null == country ? _self.country : country // ignore: cast_nullable_to_non_nullable
as String,lat: null == lat ? _self.lat : lat // ignore: cast_nullable_to_non_nullable
as double,lon: null == lon ? _self.lon : lon // ignore: cast_nullable_to_non_nullable
as double,state: freezed == state ? _self.state : state // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}



/// @nodoc
@JsonSerializable()

class _WeatherCityDto implements WeatherCityDto {
  const _WeatherCityDto({required this.name, required this.country, required this.lat, required this.lon, this.state});
  factory _WeatherCityDto.fromJson(Map<String, dynamic> json) => _$WeatherCityDtoFromJson(json);

@override final  String name;
@override final  String country;
@override final  double lat;
@override final  double lon;
@override final  String? state;

/// Create a copy of WeatherCityDto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$WeatherCityDtoCopyWith<_WeatherCityDto> get copyWith => __$WeatherCityDtoCopyWithImpl<_WeatherCityDto>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$WeatherCityDtoToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _WeatherCityDto&&(identical(other.name, name) || other.name == name)&&(identical(other.country, country) || other.country == country)&&(identical(other.lat, lat) || other.lat == lat)&&(identical(other.lon, lon) || other.lon == lon)&&(identical(other.state, state) || other.state == state));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,name,country,lat,lon,state);
}

@override
String toString() {
    return 'WeatherCityDto(name: $name, country: $country, lat: $lat, lon: $lon, state: $state)';
}


}

/// @nodoc
abstract mixin class _$WeatherCityDtoCopyWith<$Res> implements $WeatherCityDtoCopyWith<$Res> {
  factory _$WeatherCityDtoCopyWith(_WeatherCityDto value, $Res Function(_WeatherCityDto) _then) = __$WeatherCityDtoCopyWithImpl;
@override @useResult
$Res call({
 String name, String country, double lat, double lon, String? state
});




}
/// @nodoc
class __$WeatherCityDtoCopyWithImpl<$Res>
    implements _$WeatherCityDtoCopyWith<$Res> {
  __$WeatherCityDtoCopyWithImpl(this._self, this._then);

  final _WeatherCityDto _self;
  final $Res Function(_WeatherCityDto) _then;

/// Create a copy of WeatherCityDto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? name = null,Object? country = null,Object? lat = null,Object? lon = null,Object? state = freezed,}) {
  return _then(_WeatherCityDto(
name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,country: null == country ? _self.country : country // ignore: cast_nullable_to_non_nullable
as String,lat: null == lat ? _self.lat : lat // ignore: cast_nullable_to_non_nullable
as double,lon: null == lon ? _self.lon : lon // ignore: cast_nullable_to_non_nullable
as double,state: freezed == state ? _self.state : state // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

// dart format on
