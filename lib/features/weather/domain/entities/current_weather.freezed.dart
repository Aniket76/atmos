// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'current_weather.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$CurrentWeather {

/// Temperature in °C.
 double get temp;/// Perceived temperature in °C.
 double get feelsLike;/// Lowest temperature across the area right now, in °C.
 double get tempMin;/// Highest temperature across the area right now, in °C.
 double get tempMax;/// Relative humidity, 0–100.
 int get humidity;/// Sea-level pressure in hPa.
 int get pressure;/// Wind speed in m/s.
 double get windSpeed;/// Wind direction in degrees, the direction it blows from.
 int get windDeg;/// Cloud cover, 0–100.
 int get clouds;/// The sky.
 WeatherCondition get condition;/// Sunrise, in UTC.
 DateTime get sunrise;/// Sunset, in UTC.
 DateTime get sunset;/// The city's offset from UTC (D4).
 Duration get timezoneOffset;/// Visibility in metres, or null when the API gives none.
 int? get visibility;
/// Create a copy of CurrentWeather
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$CurrentWeatherCopyWith<CurrentWeather> get copyWith => _$CurrentWeatherCopyWithImpl<CurrentWeather>(this as CurrentWeather, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as CurrentWeather;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is CurrentWeather&&(identical(other.temp, _this.temp) || other.temp == _this.temp)&&(identical(other.feelsLike, _this.feelsLike) || other.feelsLike == _this.feelsLike)&&(identical(other.tempMin, _this.tempMin) || other.tempMin == _this.tempMin)&&(identical(other.tempMax, _this.tempMax) || other.tempMax == _this.tempMax)&&(identical(other.humidity, _this.humidity) || other.humidity == _this.humidity)&&(identical(other.pressure, _this.pressure) || other.pressure == _this.pressure)&&(identical(other.windSpeed, _this.windSpeed) || other.windSpeed == _this.windSpeed)&&(identical(other.windDeg, _this.windDeg) || other.windDeg == _this.windDeg)&&(identical(other.clouds, _this.clouds) || other.clouds == _this.clouds)&&(identical(other.condition, _this.condition) || other.condition == _this.condition)&&(identical(other.sunrise, _this.sunrise) || other.sunrise == _this.sunrise)&&(identical(other.sunset, _this.sunset) || other.sunset == _this.sunset)&&(identical(other.timezoneOffset, _this.timezoneOffset) || other.timezoneOffset == _this.timezoneOffset)&&(identical(other.visibility, _this.visibility) || other.visibility == _this.visibility));
}


@override
int get hashCode {
  final _this = this as CurrentWeather;
  return Object.hash(runtimeType,_this.temp,_this.feelsLike,_this.tempMin,_this.tempMax,_this.humidity,_this.pressure,_this.windSpeed,_this.windDeg,_this.clouds,_this.condition,_this.sunrise,_this.sunset,_this.timezoneOffset,_this.visibility);
}

@override
String toString() {
  final _this = this as CurrentWeather;
  return 'CurrentWeather(temp: ${_this.temp}, feelsLike: ${_this.feelsLike}, tempMin: ${_this.tempMin}, tempMax: ${_this.tempMax}, humidity: ${_this.humidity}, pressure: ${_this.pressure}, windSpeed: ${_this.windSpeed}, windDeg: ${_this.windDeg}, clouds: ${_this.clouds}, condition: ${_this.condition}, sunrise: ${_this.sunrise}, sunset: ${_this.sunset}, timezoneOffset: ${_this.timezoneOffset}, visibility: ${_this.visibility})';
}


}

/// @nodoc
abstract mixin class $CurrentWeatherCopyWith<$Res>  {
  factory $CurrentWeatherCopyWith(CurrentWeather value, $Res Function(CurrentWeather) _then) = _$CurrentWeatherCopyWithImpl;
@useResult
$Res call({
 double temp, double feelsLike, double tempMin, double tempMax, int humidity, int pressure, double windSpeed, int windDeg, int clouds, WeatherCondition condition, DateTime sunrise, DateTime sunset, Duration timezoneOffset, int? visibility
});


$WeatherConditionCopyWith<$Res> get condition;

}
/// @nodoc
class _$CurrentWeatherCopyWithImpl<$Res>
    implements $CurrentWeatherCopyWith<$Res> {
  _$CurrentWeatherCopyWithImpl(this._self, this._then);

  final CurrentWeather _self;
  final $Res Function(CurrentWeather) _then;

/// Create a copy of CurrentWeather
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? temp = null,Object? feelsLike = null,Object? tempMin = null,Object? tempMax = null,Object? humidity = null,Object? pressure = null,Object? windSpeed = null,Object? windDeg = null,Object? clouds = null,Object? condition = null,Object? sunrise = null,Object? sunset = null,Object? timezoneOffset = null,Object? visibility = freezed,}) {
  return _then(CurrentWeather(
temp: null == temp ? _self.temp : temp // ignore: cast_nullable_to_non_nullable
as double,feelsLike: null == feelsLike ? _self.feelsLike : feelsLike // ignore: cast_nullable_to_non_nullable
as double,tempMin: null == tempMin ? _self.tempMin : tempMin // ignore: cast_nullable_to_non_nullable
as double,tempMax: null == tempMax ? _self.tempMax : tempMax // ignore: cast_nullable_to_non_nullable
as double,humidity: null == humidity ? _self.humidity : humidity // ignore: cast_nullable_to_non_nullable
as int,pressure: null == pressure ? _self.pressure : pressure // ignore: cast_nullable_to_non_nullable
as int,windSpeed: null == windSpeed ? _self.windSpeed : windSpeed // ignore: cast_nullable_to_non_nullable
as double,windDeg: null == windDeg ? _self.windDeg : windDeg // ignore: cast_nullable_to_non_nullable
as int,clouds: null == clouds ? _self.clouds : clouds // ignore: cast_nullable_to_non_nullable
as int,condition: null == condition ? _self.condition : condition // ignore: cast_nullable_to_non_nullable
as WeatherCondition,sunrise: null == sunrise ? _self.sunrise : sunrise // ignore: cast_nullable_to_non_nullable
as DateTime,sunset: null == sunset ? _self.sunset : sunset // ignore: cast_nullable_to_non_nullable
as DateTime,timezoneOffset: null == timezoneOffset ? _self.timezoneOffset : timezoneOffset // ignore: cast_nullable_to_non_nullable
as Duration,visibility: freezed == visibility ? _self.visibility : visibility // ignore: cast_nullable_to_non_nullable
as int?,
  ));
}
/// Create a copy of CurrentWeather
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


class _CurrentWeather implements CurrentWeather {
  const _CurrentWeather({required this.temp, required this.feelsLike, required this.tempMin, required this.tempMax, required this.humidity, required this.pressure, required this.windSpeed, required this.windDeg, required this.clouds, required this.condition, required this.sunrise, required this.sunset, required this.timezoneOffset, this.visibility});
  

/// Temperature in °C.
@override final  double temp;
/// Perceived temperature in °C.
@override final  double feelsLike;
/// Lowest temperature across the area right now, in °C.
@override final  double tempMin;
/// Highest temperature across the area right now, in °C.
@override final  double tempMax;
/// Relative humidity, 0–100.
@override final  int humidity;
/// Sea-level pressure in hPa.
@override final  int pressure;
/// Wind speed in m/s.
@override final  double windSpeed;
/// Wind direction in degrees, the direction it blows from.
@override final  int windDeg;
/// Cloud cover, 0–100.
@override final  int clouds;
/// The sky.
@override final  WeatherCondition condition;
/// Sunrise, in UTC.
@override final  DateTime sunrise;
/// Sunset, in UTC.
@override final  DateTime sunset;
/// The city's offset from UTC (D4).
@override final  Duration timezoneOffset;
/// Visibility in metres, or null when the API gives none.
@override final  int? visibility;

/// Create a copy of CurrentWeather
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$CurrentWeatherCopyWith<_CurrentWeather> get copyWith => __$CurrentWeatherCopyWithImpl<_CurrentWeather>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _CurrentWeather&&(identical(other.temp, temp) || other.temp == temp)&&(identical(other.feelsLike, feelsLike) || other.feelsLike == feelsLike)&&(identical(other.tempMin, tempMin) || other.tempMin == tempMin)&&(identical(other.tempMax, tempMax) || other.tempMax == tempMax)&&(identical(other.humidity, humidity) || other.humidity == humidity)&&(identical(other.pressure, pressure) || other.pressure == pressure)&&(identical(other.windSpeed, windSpeed) || other.windSpeed == windSpeed)&&(identical(other.windDeg, windDeg) || other.windDeg == windDeg)&&(identical(other.clouds, clouds) || other.clouds == clouds)&&(identical(other.condition, condition) || other.condition == condition)&&(identical(other.sunrise, sunrise) || other.sunrise == sunrise)&&(identical(other.sunset, sunset) || other.sunset == sunset)&&(identical(other.timezoneOffset, timezoneOffset) || other.timezoneOffset == timezoneOffset)&&(identical(other.visibility, visibility) || other.visibility == visibility));
}


@override
int get hashCode {
    return Object.hash(runtimeType,temp,feelsLike,tempMin,tempMax,humidity,pressure,windSpeed,windDeg,clouds,condition,sunrise,sunset,timezoneOffset,visibility);
}

@override
String toString() {
    return 'CurrentWeather(temp: $temp, feelsLike: $feelsLike, tempMin: $tempMin, tempMax: $tempMax, humidity: $humidity, pressure: $pressure, windSpeed: $windSpeed, windDeg: $windDeg, clouds: $clouds, condition: $condition, sunrise: $sunrise, sunset: $sunset, timezoneOffset: $timezoneOffset, visibility: $visibility)';
}


}

/// @nodoc
abstract mixin class _$CurrentWeatherCopyWith<$Res> implements $CurrentWeatherCopyWith<$Res> {
  factory _$CurrentWeatherCopyWith(_CurrentWeather value, $Res Function(_CurrentWeather) _then) = __$CurrentWeatherCopyWithImpl;
@override @useResult
$Res call({
 double temp, double feelsLike, double tempMin, double tempMax, int humidity, int pressure, double windSpeed, int windDeg, int clouds, WeatherCondition condition, DateTime sunrise, DateTime sunset, Duration timezoneOffset, int? visibility
});


@override $WeatherConditionCopyWith<$Res> get condition;

}
/// @nodoc
class __$CurrentWeatherCopyWithImpl<$Res>
    implements _$CurrentWeatherCopyWith<$Res> {
  __$CurrentWeatherCopyWithImpl(this._self, this._then);

  final _CurrentWeather _self;
  final $Res Function(_CurrentWeather) _then;

/// Create a copy of CurrentWeather
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? temp = null,Object? feelsLike = null,Object? tempMin = null,Object? tempMax = null,Object? humidity = null,Object? pressure = null,Object? windSpeed = null,Object? windDeg = null,Object? clouds = null,Object? condition = null,Object? sunrise = null,Object? sunset = null,Object? timezoneOffset = null,Object? visibility = freezed,}) {
  return _then(_CurrentWeather(
temp: null == temp ? _self.temp : temp // ignore: cast_nullable_to_non_nullable
as double,feelsLike: null == feelsLike ? _self.feelsLike : feelsLike // ignore: cast_nullable_to_non_nullable
as double,tempMin: null == tempMin ? _self.tempMin : tempMin // ignore: cast_nullable_to_non_nullable
as double,tempMax: null == tempMax ? _self.tempMax : tempMax // ignore: cast_nullable_to_non_nullable
as double,humidity: null == humidity ? _self.humidity : humidity // ignore: cast_nullable_to_non_nullable
as int,pressure: null == pressure ? _self.pressure : pressure // ignore: cast_nullable_to_non_nullable
as int,windSpeed: null == windSpeed ? _self.windSpeed : windSpeed // ignore: cast_nullable_to_non_nullable
as double,windDeg: null == windDeg ? _self.windDeg : windDeg // ignore: cast_nullable_to_non_nullable
as int,clouds: null == clouds ? _self.clouds : clouds // ignore: cast_nullable_to_non_nullable
as int,condition: null == condition ? _self.condition : condition // ignore: cast_nullable_to_non_nullable
as WeatherCondition,sunrise: null == sunrise ? _self.sunrise : sunrise // ignore: cast_nullable_to_non_nullable
as DateTime,sunset: null == sunset ? _self.sunset : sunset // ignore: cast_nullable_to_non_nullable
as DateTime,timezoneOffset: null == timezoneOffset ? _self.timezoneOffset : timezoneOffset // ignore: cast_nullable_to_non_nullable
as Duration,visibility: freezed == visibility ? _self.visibility : visibility // ignore: cast_nullable_to_non_nullable
as int?,
  ));
}

/// Create a copy of CurrentWeather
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
