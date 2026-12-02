// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'home_city_dto.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$HomeCityDto {

 String get name; String get country; double get lat; double get lon; String? get state;
/// Create a copy of HomeCityDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$HomeCityDtoCopyWith<HomeCityDto> get copyWith => _$HomeCityDtoCopyWithImpl<HomeCityDto>(this as HomeCityDto, _$identity);

  /// Serializes this HomeCityDto to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as HomeCityDto;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is HomeCityDto&&(identical(other.name, _this.name) || other.name == _this.name)&&(identical(other.country, _this.country) || other.country == _this.country)&&(identical(other.lat, _this.lat) || other.lat == _this.lat)&&(identical(other.lon, _this.lon) || other.lon == _this.lon)&&(identical(other.state, _this.state) || other.state == _this.state));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as HomeCityDto;
  return Object.hash(runtimeType,_this.name,_this.country,_this.lat,_this.lon,_this.state);
}

@override
String toString() {
  final _this = this as HomeCityDto;
  return 'HomeCityDto(name: ${_this.name}, country: ${_this.country}, lat: ${_this.lat}, lon: ${_this.lon}, state: ${_this.state})';
}


}

/// @nodoc
abstract mixin class $HomeCityDtoCopyWith<$Res>  {
  factory $HomeCityDtoCopyWith(HomeCityDto value, $Res Function(HomeCityDto) _then) = _$HomeCityDtoCopyWithImpl;
@useResult
$Res call({
 String name, String country, double lat, double lon, String? state
});




}
/// @nodoc
class _$HomeCityDtoCopyWithImpl<$Res>
    implements $HomeCityDtoCopyWith<$Res> {
  _$HomeCityDtoCopyWithImpl(this._self, this._then);

  final HomeCityDto _self;
  final $Res Function(HomeCityDto) _then;

/// Create a copy of HomeCityDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? name = null,Object? country = null,Object? lat = null,Object? lon = null,Object? state = freezed,}) {
  return _then(HomeCityDto(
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

class _HomeCityDto implements HomeCityDto {
  const _HomeCityDto({required this.name, required this.country, required this.lat, required this.lon, this.state});
  factory _HomeCityDto.fromJson(Map<String, dynamic> json) => _$HomeCityDtoFromJson(json);

@override final  String name;
@override final  String country;
@override final  double lat;
@override final  double lon;
@override final  String? state;

/// Create a copy of HomeCityDto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$HomeCityDtoCopyWith<_HomeCityDto> get copyWith => __$HomeCityDtoCopyWithImpl<_HomeCityDto>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$HomeCityDtoToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _HomeCityDto&&(identical(other.name, name) || other.name == name)&&(identical(other.country, country) || other.country == country)&&(identical(other.lat, lat) || other.lat == lat)&&(identical(other.lon, lon) || other.lon == lon)&&(identical(other.state, state) || other.state == state));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,name,country,lat,lon,state);
}

@override
String toString() {
    return 'HomeCityDto(name: $name, country: $country, lat: $lat, lon: $lon, state: $state)';
}


}

/// @nodoc
abstract mixin class _$HomeCityDtoCopyWith<$Res> implements $HomeCityDtoCopyWith<$Res> {
  factory _$HomeCityDtoCopyWith(_HomeCityDto value, $Res Function(_HomeCityDto) _then) = __$HomeCityDtoCopyWithImpl;
@override @useResult
$Res call({
 String name, String country, double lat, double lon, String? state
});




}
/// @nodoc
class __$HomeCityDtoCopyWithImpl<$Res>
    implements _$HomeCityDtoCopyWith<$Res> {
  __$HomeCityDtoCopyWithImpl(this._self, this._then);

  final _HomeCityDto _self;
  final $Res Function(_HomeCityDto) _then;

/// Create a copy of HomeCityDto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? name = null,Object? country = null,Object? lat = null,Object? lon = null,Object? state = freezed,}) {
  return _then(_HomeCityDto(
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
