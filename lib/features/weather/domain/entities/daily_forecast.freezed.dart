// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'daily_forecast.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$DailyForecast {

/// The city-local calendar date, as a UTC-midnight `DateTime`.
 DateTime get date;/// Lowest temperature in °C.
 double get min;/// Highest temperature in °C.
 double get max;/// The day's main condition.
 WeatherCondition get dominantCondition;/// The slots that fall on this day, in time order.
 List<ForecastSlot> get slots;/// Whether this is the city-local today.
 bool get isToday;
/// Create a copy of DailyForecast
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$DailyForecastCopyWith<DailyForecast> get copyWith => _$DailyForecastCopyWithImpl<DailyForecast>(this as DailyForecast, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as DailyForecast;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is DailyForecast&&(identical(other.date, _this.date) || other.date == _this.date)&&(identical(other.min, _this.min) || other.min == _this.min)&&(identical(other.max, _this.max) || other.max == _this.max)&&(identical(other.dominantCondition, _this.dominantCondition) || other.dominantCondition == _this.dominantCondition)&&const DeepCollectionEquality().equals(other.slots, _this.slots)&&(identical(other.isToday, _this.isToday) || other.isToday == _this.isToday));
}


@override
int get hashCode {
  final _this = this as DailyForecast;
  return Object.hash(runtimeType,_this.date,_this.min,_this.max,_this.dominantCondition,const DeepCollectionEquality().hash(_this.slots),_this.isToday);
}

@override
String toString() {
  final _this = this as DailyForecast;
  return 'DailyForecast(date: ${_this.date}, min: ${_this.min}, max: ${_this.max}, dominantCondition: ${_this.dominantCondition}, slots: ${_this.slots}, isToday: ${_this.isToday})';
}


}

/// @nodoc
abstract mixin class $DailyForecastCopyWith<$Res>  {
  factory $DailyForecastCopyWith(DailyForecast value, $Res Function(DailyForecast) _then) = _$DailyForecastCopyWithImpl;
@useResult
$Res call({
 DateTime date, double min, double max, WeatherCondition dominantCondition, List<ForecastSlot> slots, bool isToday
});


$WeatherConditionCopyWith<$Res> get dominantCondition;

}
/// @nodoc
class _$DailyForecastCopyWithImpl<$Res>
    implements $DailyForecastCopyWith<$Res> {
  _$DailyForecastCopyWithImpl(this._self, this._then);

  final DailyForecast _self;
  final $Res Function(DailyForecast) _then;

/// Create a copy of DailyForecast
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? date = null,Object? min = null,Object? max = null,Object? dominantCondition = null,Object? slots = null,Object? isToday = null,}) {
  return _then(DailyForecast(
date: null == date ? _self.date : date // ignore: cast_nullable_to_non_nullable
as DateTime,min: null == min ? _self.min : min // ignore: cast_nullable_to_non_nullable
as double,max: null == max ? _self.max : max // ignore: cast_nullable_to_non_nullable
as double,dominantCondition: null == dominantCondition ? _self.dominantCondition : dominantCondition // ignore: cast_nullable_to_non_nullable
as WeatherCondition,slots: null == slots ? _self.slots : slots // ignore: cast_nullable_to_non_nullable
as List<ForecastSlot>,isToday: null == isToday ? _self.isToday : isToday // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}
/// Create a copy of DailyForecast
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$WeatherConditionCopyWith<$Res> get dominantCondition {
  
  return $WeatherConditionCopyWith<$Res>(_self.dominantCondition, (value) {
    return _then(_self.copyWith(dominantCondition: value));
  });
}
}



/// @nodoc


class _DailyForecast extends DailyForecast {
  const _DailyForecast({required this.date, required this.min, required this.max, required this.dominantCondition, required  List<ForecastSlot> slots, required this.isToday}): _slots = slots,super._();
  

/// The city-local calendar date, as a UTC-midnight `DateTime`.
@override final  DateTime date;
/// Lowest temperature in °C.
@override final  double min;
/// Highest temperature in °C.
@override final  double max;
/// The day's main condition.
@override final  WeatherCondition dominantCondition;
/// The slots that fall on this day, in time order.
 final  List<ForecastSlot> _slots;
/// The slots that fall on this day, in time order.
@override List<ForecastSlot> get slots {
  if (_slots is EqualUnmodifiableListView) return _slots;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_slots);
}

/// Whether this is the city-local today.
@override final  bool isToday;

/// Create a copy of DailyForecast
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$DailyForecastCopyWith<_DailyForecast> get copyWith => __$DailyForecastCopyWithImpl<_DailyForecast>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _DailyForecast&&(identical(other.date, date) || other.date == date)&&(identical(other.min, min) || other.min == min)&&(identical(other.max, max) || other.max == max)&&(identical(other.dominantCondition, dominantCondition) || other.dominantCondition == dominantCondition)&&const DeepCollectionEquality().equals(other.slots, _slots)&&(identical(other.isToday, isToday) || other.isToday == isToday));
}


@override
int get hashCode {
    return Object.hash(runtimeType,date,min,max,dominantCondition,const DeepCollectionEquality().hash(_slots),isToday);
}

@override
String toString() {
    return 'DailyForecast(date: $date, min: $min, max: $max, dominantCondition: $dominantCondition, slots: $slots, isToday: $isToday)';
}


}

/// @nodoc
abstract mixin class _$DailyForecastCopyWith<$Res> implements $DailyForecastCopyWith<$Res> {
  factory _$DailyForecastCopyWith(_DailyForecast value, $Res Function(_DailyForecast) _then) = __$DailyForecastCopyWithImpl;
@override @useResult
$Res call({
 DateTime date, double min, double max, WeatherCondition dominantCondition, List<ForecastSlot> slots, bool isToday
});


@override $WeatherConditionCopyWith<$Res> get dominantCondition;

}
/// @nodoc
class __$DailyForecastCopyWithImpl<$Res>
    implements _$DailyForecastCopyWith<$Res> {
  __$DailyForecastCopyWithImpl(this._self, this._then);

  final _DailyForecast _self;
  final $Res Function(_DailyForecast) _then;

/// Create a copy of DailyForecast
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? date = null,Object? min = null,Object? max = null,Object? dominantCondition = null,Object? slots = null,Object? isToday = null,}) {
  return _then(_DailyForecast(
date: null == date ? _self.date : date // ignore: cast_nullable_to_non_nullable
as DateTime,min: null == min ? _self.min : min // ignore: cast_nullable_to_non_nullable
as double,max: null == max ? _self.max : max // ignore: cast_nullable_to_non_nullable
as double,dominantCondition: null == dominantCondition ? _self.dominantCondition : dominantCondition // ignore: cast_nullable_to_non_nullable
as WeatherCondition,slots: null == slots ? _self._slots : slots // ignore: cast_nullable_to_non_nullable
as List<ForecastSlot>,isToday: null == isToday ? _self.isToday : isToday // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

/// Create a copy of DailyForecast
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$WeatherConditionCopyWith<$Res> get dominantCondition {
  
  return $WeatherConditionCopyWith<$Res>(_self.dominantCondition, (value) {
    return _then(_self.copyWith(dominantCondition: value));
  });
}
}

// dart format on
