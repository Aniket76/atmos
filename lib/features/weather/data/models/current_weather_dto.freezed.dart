// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'current_weather_dto.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$CurrentWeatherDto {

 int get dt; String get name; MainDto get main; WindDto get wind; CloudsDto get clouds; CurrentSysDto get sys; List<ConditionDto> get weather; int get timezone; int? get visibility;
/// Create a copy of CurrentWeatherDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$CurrentWeatherDtoCopyWith<CurrentWeatherDto> get copyWith => _$CurrentWeatherDtoCopyWithImpl<CurrentWeatherDto>(this as CurrentWeatherDto, _$identity);

  /// Serializes this CurrentWeatherDto to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as CurrentWeatherDto;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is CurrentWeatherDto&&(identical(other.dt, _this.dt) || other.dt == _this.dt)&&(identical(other.name, _this.name) || other.name == _this.name)&&(identical(other.main, _this.main) || other.main == _this.main)&&(identical(other.wind, _this.wind) || other.wind == _this.wind)&&(identical(other.clouds, _this.clouds) || other.clouds == _this.clouds)&&(identical(other.sys, _this.sys) || other.sys == _this.sys)&&const DeepCollectionEquality().equals(other.weather, _this.weather)&&(identical(other.timezone, _this.timezone) || other.timezone == _this.timezone)&&(identical(other.visibility, _this.visibility) || other.visibility == _this.visibility));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as CurrentWeatherDto;
  return Object.hash(runtimeType,_this.dt,_this.name,_this.main,_this.wind,_this.clouds,_this.sys,const DeepCollectionEquality().hash(_this.weather),_this.timezone,_this.visibility);
}

@override
String toString() {
  final _this = this as CurrentWeatherDto;
  return 'CurrentWeatherDto(dt: ${_this.dt}, name: ${_this.name}, main: ${_this.main}, wind: ${_this.wind}, clouds: ${_this.clouds}, sys: ${_this.sys}, weather: ${_this.weather}, timezone: ${_this.timezone}, visibility: ${_this.visibility})';
}


}

/// @nodoc
abstract mixin class $CurrentWeatherDtoCopyWith<$Res>  {
  factory $CurrentWeatherDtoCopyWith(CurrentWeatherDto value, $Res Function(CurrentWeatherDto) _then) = _$CurrentWeatherDtoCopyWithImpl;
@useResult
$Res call({
 int dt, String name, MainDto main, WindDto wind, CloudsDto clouds, CurrentSysDto sys, List<ConditionDto> weather, int timezone, int? visibility
});


$MainDtoCopyWith<$Res> get main;$WindDtoCopyWith<$Res> get wind;$CloudsDtoCopyWith<$Res> get clouds;$CurrentSysDtoCopyWith<$Res> get sys;

}
/// @nodoc
class _$CurrentWeatherDtoCopyWithImpl<$Res>
    implements $CurrentWeatherDtoCopyWith<$Res> {
  _$CurrentWeatherDtoCopyWithImpl(this._self, this._then);

  final CurrentWeatherDto _self;
  final $Res Function(CurrentWeatherDto) _then;

/// Create a copy of CurrentWeatherDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? dt = null,Object? name = null,Object? main = null,Object? wind = null,Object? clouds = null,Object? sys = null,Object? weather = null,Object? timezone = null,Object? visibility = freezed,}) {
  return _then(CurrentWeatherDto(
dt: null == dt ? _self.dt : dt // ignore: cast_nullable_to_non_nullable
as int,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,main: null == main ? _self.main : main // ignore: cast_nullable_to_non_nullable
as MainDto,wind: null == wind ? _self.wind : wind // ignore: cast_nullable_to_non_nullable
as WindDto,clouds: null == clouds ? _self.clouds : clouds // ignore: cast_nullable_to_non_nullable
as CloudsDto,sys: null == sys ? _self.sys : sys // ignore: cast_nullable_to_non_nullable
as CurrentSysDto,weather: null == weather ? _self.weather : weather // ignore: cast_nullable_to_non_nullable
as List<ConditionDto>,timezone: null == timezone ? _self.timezone : timezone // ignore: cast_nullable_to_non_nullable
as int,visibility: freezed == visibility ? _self.visibility : visibility // ignore: cast_nullable_to_non_nullable
as int?,
  ));
}
/// Create a copy of CurrentWeatherDto
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$MainDtoCopyWith<$Res> get main {
  
  return $MainDtoCopyWith<$Res>(_self.main, (value) {
    return _then(_self.copyWith(main: value));
  });
}/// Create a copy of CurrentWeatherDto
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$WindDtoCopyWith<$Res> get wind {
  
  return $WindDtoCopyWith<$Res>(_self.wind, (value) {
    return _then(_self.copyWith(wind: value));
  });
}/// Create a copy of CurrentWeatherDto
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$CloudsDtoCopyWith<$Res> get clouds {
  
  return $CloudsDtoCopyWith<$Res>(_self.clouds, (value) {
    return _then(_self.copyWith(clouds: value));
  });
}/// Create a copy of CurrentWeatherDto
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$CurrentSysDtoCopyWith<$Res> get sys {
  
  return $CurrentSysDtoCopyWith<$Res>(_self.sys, (value) {
    return _then(_self.copyWith(sys: value));
  });
}
}



/// @nodoc
@JsonSerializable()

class _CurrentWeatherDto implements CurrentWeatherDto {
  const _CurrentWeatherDto({required this.dt, required this.name, required this.main, required this.wind, required this.clouds, required this.sys, required  List<ConditionDto> weather, required this.timezone, this.visibility}): _weather = weather;
  factory _CurrentWeatherDto.fromJson(Map<String, dynamic> json) => _$CurrentWeatherDtoFromJson(json);

@override final  int dt;
@override final  String name;
@override final  MainDto main;
@override final  WindDto wind;
@override final  CloudsDto clouds;
@override final  CurrentSysDto sys;
 final  List<ConditionDto> _weather;
@override List<ConditionDto> get weather {
  if (_weather is EqualUnmodifiableListView) return _weather;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_weather);
}

@override final  int timezone;
@override final  int? visibility;

/// Create a copy of CurrentWeatherDto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$CurrentWeatherDtoCopyWith<_CurrentWeatherDto> get copyWith => __$CurrentWeatherDtoCopyWithImpl<_CurrentWeatherDto>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$CurrentWeatherDtoToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _CurrentWeatherDto&&(identical(other.dt, dt) || other.dt == dt)&&(identical(other.name, name) || other.name == name)&&(identical(other.main, main) || other.main == main)&&(identical(other.wind, wind) || other.wind == wind)&&(identical(other.clouds, clouds) || other.clouds == clouds)&&(identical(other.sys, sys) || other.sys == sys)&&const DeepCollectionEquality().equals(other.weather, _weather)&&(identical(other.timezone, timezone) || other.timezone == timezone)&&(identical(other.visibility, visibility) || other.visibility == visibility));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,dt,name,main,wind,clouds,sys,const DeepCollectionEquality().hash(_weather),timezone,visibility);
}

@override
String toString() {
    return 'CurrentWeatherDto(dt: $dt, name: $name, main: $main, wind: $wind, clouds: $clouds, sys: $sys, weather: $weather, timezone: $timezone, visibility: $visibility)';
}


}

/// @nodoc
abstract mixin class _$CurrentWeatherDtoCopyWith<$Res> implements $CurrentWeatherDtoCopyWith<$Res> {
  factory _$CurrentWeatherDtoCopyWith(_CurrentWeatherDto value, $Res Function(_CurrentWeatherDto) _then) = __$CurrentWeatherDtoCopyWithImpl;
@override @useResult
$Res call({
 int dt, String name, MainDto main, WindDto wind, CloudsDto clouds, CurrentSysDto sys, List<ConditionDto> weather, int timezone, int? visibility
});


@override $MainDtoCopyWith<$Res> get main;@override $WindDtoCopyWith<$Res> get wind;@override $CloudsDtoCopyWith<$Res> get clouds;@override $CurrentSysDtoCopyWith<$Res> get sys;

}
/// @nodoc
class __$CurrentWeatherDtoCopyWithImpl<$Res>
    implements _$CurrentWeatherDtoCopyWith<$Res> {
  __$CurrentWeatherDtoCopyWithImpl(this._self, this._then);

  final _CurrentWeatherDto _self;
  final $Res Function(_CurrentWeatherDto) _then;

/// Create a copy of CurrentWeatherDto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? dt = null,Object? name = null,Object? main = null,Object? wind = null,Object? clouds = null,Object? sys = null,Object? weather = null,Object? timezone = null,Object? visibility = freezed,}) {
  return _then(_CurrentWeatherDto(
dt: null == dt ? _self.dt : dt // ignore: cast_nullable_to_non_nullable
as int,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,main: null == main ? _self.main : main // ignore: cast_nullable_to_non_nullable
as MainDto,wind: null == wind ? _self.wind : wind // ignore: cast_nullable_to_non_nullable
as WindDto,clouds: null == clouds ? _self.clouds : clouds // ignore: cast_nullable_to_non_nullable
as CloudsDto,sys: null == sys ? _self.sys : sys // ignore: cast_nullable_to_non_nullable
as CurrentSysDto,weather: null == weather ? _self._weather : weather // ignore: cast_nullable_to_non_nullable
as List<ConditionDto>,timezone: null == timezone ? _self.timezone : timezone // ignore: cast_nullable_to_non_nullable
as int,visibility: freezed == visibility ? _self.visibility : visibility // ignore: cast_nullable_to_non_nullable
as int?,
  ));
}

/// Create a copy of CurrentWeatherDto
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$MainDtoCopyWith<$Res> get main {
  
  return $MainDtoCopyWith<$Res>(_self.main, (value) {
    return _then(_self.copyWith(main: value));
  });
}/// Create a copy of CurrentWeatherDto
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$WindDtoCopyWith<$Res> get wind {
  
  return $WindDtoCopyWith<$Res>(_self.wind, (value) {
    return _then(_self.copyWith(wind: value));
  });
}/// Create a copy of CurrentWeatherDto
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$CloudsDtoCopyWith<$Res> get clouds {
  
  return $CloudsDtoCopyWith<$Res>(_self.clouds, (value) {
    return _then(_self.copyWith(clouds: value));
  });
}/// Create a copy of CurrentWeatherDto
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$CurrentSysDtoCopyWith<$Res> get sys {
  
  return $CurrentSysDtoCopyWith<$Res>(_self.sys, (value) {
    return _then(_self.copyWith(sys: value));
  });
}
}

// dart format on
