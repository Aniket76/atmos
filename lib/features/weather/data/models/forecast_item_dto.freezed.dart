// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'forecast_item_dto.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$ForecastItemDto {

 int get dt; MainDto get main; List<ConditionDto> get weather; WindDto get wind; ForecastSysDto get sys; double? get pop;
/// Create a copy of ForecastItemDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ForecastItemDtoCopyWith<ForecastItemDto> get copyWith => _$ForecastItemDtoCopyWithImpl<ForecastItemDto>(this as ForecastItemDto, _$identity);

  /// Serializes this ForecastItemDto to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as ForecastItemDto;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ForecastItemDto&&(identical(other.dt, _this.dt) || other.dt == _this.dt)&&(identical(other.main, _this.main) || other.main == _this.main)&&const DeepCollectionEquality().equals(other.weather, _this.weather)&&(identical(other.wind, _this.wind) || other.wind == _this.wind)&&(identical(other.sys, _this.sys) || other.sys == _this.sys)&&(identical(other.pop, _this.pop) || other.pop == _this.pop));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as ForecastItemDto;
  return Object.hash(runtimeType,_this.dt,_this.main,const DeepCollectionEquality().hash(_this.weather),_this.wind,_this.sys,_this.pop);
}

@override
String toString() {
  final _this = this as ForecastItemDto;
  return 'ForecastItemDto(dt: ${_this.dt}, main: ${_this.main}, weather: ${_this.weather}, wind: ${_this.wind}, sys: ${_this.sys}, pop: ${_this.pop})';
}


}

/// @nodoc
abstract mixin class $ForecastItemDtoCopyWith<$Res>  {
  factory $ForecastItemDtoCopyWith(ForecastItemDto value, $Res Function(ForecastItemDto) _then) = _$ForecastItemDtoCopyWithImpl;
@useResult
$Res call({
 int dt, MainDto main, List<ConditionDto> weather, WindDto wind, ForecastSysDto sys, double? pop
});


$MainDtoCopyWith<$Res> get main;$WindDtoCopyWith<$Res> get wind;$ForecastSysDtoCopyWith<$Res> get sys;

}
/// @nodoc
class _$ForecastItemDtoCopyWithImpl<$Res>
    implements $ForecastItemDtoCopyWith<$Res> {
  _$ForecastItemDtoCopyWithImpl(this._self, this._then);

  final ForecastItemDto _self;
  final $Res Function(ForecastItemDto) _then;

/// Create a copy of ForecastItemDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? dt = null,Object? main = null,Object? weather = null,Object? wind = null,Object? sys = null,Object? pop = freezed,}) {
  return _then(ForecastItemDto(
dt: null == dt ? _self.dt : dt // ignore: cast_nullable_to_non_nullable
as int,main: null == main ? _self.main : main // ignore: cast_nullable_to_non_nullable
as MainDto,weather: null == weather ? _self.weather : weather // ignore: cast_nullable_to_non_nullable
as List<ConditionDto>,wind: null == wind ? _self.wind : wind // ignore: cast_nullable_to_non_nullable
as WindDto,sys: null == sys ? _self.sys : sys // ignore: cast_nullable_to_non_nullable
as ForecastSysDto,pop: freezed == pop ? _self.pop : pop // ignore: cast_nullable_to_non_nullable
as double?,
  ));
}
/// Create a copy of ForecastItemDto
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$MainDtoCopyWith<$Res> get main {
  
  return $MainDtoCopyWith<$Res>(_self.main, (value) {
    return _then(_self.copyWith(main: value));
  });
}/// Create a copy of ForecastItemDto
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$WindDtoCopyWith<$Res> get wind {
  
  return $WindDtoCopyWith<$Res>(_self.wind, (value) {
    return _then(_self.copyWith(wind: value));
  });
}/// Create a copy of ForecastItemDto
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ForecastSysDtoCopyWith<$Res> get sys {
  
  return $ForecastSysDtoCopyWith<$Res>(_self.sys, (value) {
    return _then(_self.copyWith(sys: value));
  });
}
}



/// @nodoc
@JsonSerializable()

class _ForecastItemDto implements ForecastItemDto {
  const _ForecastItemDto({required this.dt, required this.main, required  List<ConditionDto> weather, required this.wind, required this.sys, this.pop}): _weather = weather;
  factory _ForecastItemDto.fromJson(Map<String, dynamic> json) => _$ForecastItemDtoFromJson(json);

@override final  int dt;
@override final  MainDto main;
 final  List<ConditionDto> _weather;
@override List<ConditionDto> get weather {
  if (_weather is EqualUnmodifiableListView) return _weather;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_weather);
}

@override final  WindDto wind;
@override final  ForecastSysDto sys;
@override final  double? pop;

/// Create a copy of ForecastItemDto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ForecastItemDtoCopyWith<_ForecastItemDto> get copyWith => __$ForecastItemDtoCopyWithImpl<_ForecastItemDto>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$ForecastItemDtoToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ForecastItemDto&&(identical(other.dt, dt) || other.dt == dt)&&(identical(other.main, main) || other.main == main)&&const DeepCollectionEquality().equals(other.weather, _weather)&&(identical(other.wind, wind) || other.wind == wind)&&(identical(other.sys, sys) || other.sys == sys)&&(identical(other.pop, pop) || other.pop == pop));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,dt,main,const DeepCollectionEquality().hash(_weather),wind,sys,pop);
}

@override
String toString() {
    return 'ForecastItemDto(dt: $dt, main: $main, weather: $weather, wind: $wind, sys: $sys, pop: $pop)';
}


}

/// @nodoc
abstract mixin class _$ForecastItemDtoCopyWith<$Res> implements $ForecastItemDtoCopyWith<$Res> {
  factory _$ForecastItemDtoCopyWith(_ForecastItemDto value, $Res Function(_ForecastItemDto) _then) = __$ForecastItemDtoCopyWithImpl;
@override @useResult
$Res call({
 int dt, MainDto main, List<ConditionDto> weather, WindDto wind, ForecastSysDto sys, double? pop
});


@override $MainDtoCopyWith<$Res> get main;@override $WindDtoCopyWith<$Res> get wind;@override $ForecastSysDtoCopyWith<$Res> get sys;

}
/// @nodoc
class __$ForecastItemDtoCopyWithImpl<$Res>
    implements _$ForecastItemDtoCopyWith<$Res> {
  __$ForecastItemDtoCopyWithImpl(this._self, this._then);

  final _ForecastItemDto _self;
  final $Res Function(_ForecastItemDto) _then;

/// Create a copy of ForecastItemDto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? dt = null,Object? main = null,Object? weather = null,Object? wind = null,Object? sys = null,Object? pop = freezed,}) {
  return _then(_ForecastItemDto(
dt: null == dt ? _self.dt : dt // ignore: cast_nullable_to_non_nullable
as int,main: null == main ? _self.main : main // ignore: cast_nullable_to_non_nullable
as MainDto,weather: null == weather ? _self._weather : weather // ignore: cast_nullable_to_non_nullable
as List<ConditionDto>,wind: null == wind ? _self.wind : wind // ignore: cast_nullable_to_non_nullable
as WindDto,sys: null == sys ? _self.sys : sys // ignore: cast_nullable_to_non_nullable
as ForecastSysDto,pop: freezed == pop ? _self.pop : pop // ignore: cast_nullable_to_non_nullable
as double?,
  ));
}

/// Create a copy of ForecastItemDto
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$MainDtoCopyWith<$Res> get main {
  
  return $MainDtoCopyWith<$Res>(_self.main, (value) {
    return _then(_self.copyWith(main: value));
  });
}/// Create a copy of ForecastItemDto
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$WindDtoCopyWith<$Res> get wind {
  
  return $WindDtoCopyWith<$Res>(_self.wind, (value) {
    return _then(_self.copyWith(wind: value));
  });
}/// Create a copy of ForecastItemDto
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ForecastSysDtoCopyWith<$Res> get sys {
  
  return $ForecastSysDtoCopyWith<$Res>(_self.sys, (value) {
    return _then(_self.copyWith(sys: value));
  });
}
}

// dart format on
