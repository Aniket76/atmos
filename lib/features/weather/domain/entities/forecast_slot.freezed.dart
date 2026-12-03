// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'forecast_slot.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$ForecastSlot {

/// The start of the step, in UTC.
 DateTime get time;/// Temperature in °C.
 double get temp;/// The sky.
 WeatherCondition get condition;/// Chance of precipitation, 0–1.
 double get pop;/// Wind speed in m/s.
 double get windSpeed;/// Relative humidity, 0–100.
 int get humidity;
/// Create a copy of ForecastSlot
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ForecastSlotCopyWith<ForecastSlot> get copyWith => _$ForecastSlotCopyWithImpl<ForecastSlot>(this as ForecastSlot, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as ForecastSlot;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ForecastSlot&&(identical(other.time, _this.time) || other.time == _this.time)&&(identical(other.temp, _this.temp) || other.temp == _this.temp)&&(identical(other.condition, _this.condition) || other.condition == _this.condition)&&(identical(other.pop, _this.pop) || other.pop == _this.pop)&&(identical(other.windSpeed, _this.windSpeed) || other.windSpeed == _this.windSpeed)&&(identical(other.humidity, _this.humidity) || other.humidity == _this.humidity));
}


@override
int get hashCode {
  final _this = this as ForecastSlot;
  return Object.hash(runtimeType,_this.time,_this.temp,_this.condition,_this.pop,_this.windSpeed,_this.humidity);
}

@override
String toString() {
  final _this = this as ForecastSlot;
  return 'ForecastSlot(time: ${_this.time}, temp: ${_this.temp}, condition: ${_this.condition}, pop: ${_this.pop}, windSpeed: ${_this.windSpeed}, humidity: ${_this.humidity})';
}


}

/// @nodoc
abstract mixin class $ForecastSlotCopyWith<$Res>  {
  factory $ForecastSlotCopyWith(ForecastSlot value, $Res Function(ForecastSlot) _then) = _$ForecastSlotCopyWithImpl;
@useResult
$Res call({
 DateTime time, double temp, WeatherCondition condition, double pop, double windSpeed, int humidity
});


$WeatherConditionCopyWith<$Res> get condition;

}
/// @nodoc
class _$ForecastSlotCopyWithImpl<$Res>
    implements $ForecastSlotCopyWith<$Res> {
  _$ForecastSlotCopyWithImpl(this._self, this._then);

  final ForecastSlot _self;
  final $Res Function(ForecastSlot) _then;

/// Create a copy of ForecastSlot
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? time = null,Object? temp = null,Object? condition = null,Object? pop = null,Object? windSpeed = null,Object? humidity = null,}) {
  return _then(ForecastSlot(
time: null == time ? _self.time : time // ignore: cast_nullable_to_non_nullable
as DateTime,temp: null == temp ? _self.temp : temp // ignore: cast_nullable_to_non_nullable
as double,condition: null == condition ? _self.condition : condition // ignore: cast_nullable_to_non_nullable
as WeatherCondition,pop: null == pop ? _self.pop : pop // ignore: cast_nullable_to_non_nullable
as double,windSpeed: null == windSpeed ? _self.windSpeed : windSpeed // ignore: cast_nullable_to_non_nullable
as double,humidity: null == humidity ? _self.humidity : humidity // ignore: cast_nullable_to_non_nullable
as int,
  ));
}
/// Create a copy of ForecastSlot
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$WeatherConditionCopyWith<$Res> get condition {
  
  return $WeatherConditionCopyWith<$Res>(_self.condition, (value) {
    return _then(_self.copyWith(condition: value));
  });
}
}



/// @nodoc


class _ForecastSlot implements ForecastSlot {
  const _ForecastSlot({required this.time, required this.temp, required this.condition, required this.pop, required this.windSpeed, required this.humidity});
  

/// The start of the step, in UTC.
@override final  DateTime time;
/// Temperature in °C.
@override final  double temp;
/// The sky.
@override final  WeatherCondition condition;
/// Chance of precipitation, 0–1.
@override final  double pop;
/// Wind speed in m/s.
@override final  double windSpeed;
/// Relative humidity, 0–100.
@override final  int humidity;

/// Create a copy of ForecastSlot
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ForecastSlotCopyWith<_ForecastSlot> get copyWith => __$ForecastSlotCopyWithImpl<_ForecastSlot>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ForecastSlot&&(identical(other.time, time) || other.time == time)&&(identical(other.temp, temp) || other.temp == temp)&&(identical(other.condition, condition) || other.condition == condition)&&(identical(other.pop, pop) || other.pop == pop)&&(identical(other.windSpeed, windSpeed) || other.windSpeed == windSpeed)&&(identical(other.humidity, humidity) || other.humidity == humidity));
}


@override
int get hashCode {
    return Object.hash(runtimeType,time,temp,condition,pop,windSpeed,humidity);
}

@override
String toString() {
    return 'ForecastSlot(time: $time, temp: $temp, condition: $condition, pop: $pop, windSpeed: $windSpeed, humidity: $humidity)';
}


}

/// @nodoc
abstract mixin class _$ForecastSlotCopyWith<$Res> implements $ForecastSlotCopyWith<$Res> {
  factory _$ForecastSlotCopyWith(_ForecastSlot value, $Res Function(_ForecastSlot) _then) = __$ForecastSlotCopyWithImpl;
@override @useResult
$Res call({
 DateTime time, double temp, WeatherCondition condition, double pop, double windSpeed, int humidity
});


@override $WeatherConditionCopyWith<$Res> get condition;

}
/// @nodoc
class __$ForecastSlotCopyWithImpl<$Res>
    implements _$ForecastSlotCopyWith<$Res> {
  __$ForecastSlotCopyWithImpl(this._self, this._then);

  final _ForecastSlot _self;
  final $Res Function(_ForecastSlot) _then;

/// Create a copy of ForecastSlot
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? time = null,Object? temp = null,Object? condition = null,Object? pop = null,Object? windSpeed = null,Object? humidity = null,}) {
  return _then(_ForecastSlot(
time: null == time ? _self.time : time // ignore: cast_nullable_to_non_nullable
as DateTime,temp: null == temp ? _self.temp : temp // ignore: cast_nullable_to_non_nullable
as double,condition: null == condition ? _self.condition : condition // ignore: cast_nullable_to_non_nullable
as WeatherCondition,pop: null == pop ? _self.pop : pop // ignore: cast_nullable_to_non_nullable
as double,windSpeed: null == windSpeed ? _self.windSpeed : windSpeed // ignore: cast_nullable_to_non_nullable
as double,humidity: null == humidity ? _self.humidity : humidity // ignore: cast_nullable_to_non_nullable
as int,
  ));
}

/// Create a copy of ForecastSlot
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$WeatherConditionCopyWith<$Res> get condition {
  
  return $WeatherConditionCopyWith<$Res>(_self.condition, (value) {
    return _then(_self.copyWith(condition: value));
  });
}
}

// dart format on
