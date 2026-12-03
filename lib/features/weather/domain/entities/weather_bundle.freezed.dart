// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'weather_bundle.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$WeatherBundle {

/// The place the weather is for.
 City get city;/// Weather right now.
 CurrentWeather get current;/// The next forecast slots after now, at most [hourlyCount].
 List<ForecastSlot> get hourly;/// Up to [dailyCount] days, built by the D5 aggregator.
 List<DailyForecast> get daily;/// When the data was fetched, in UTC.
 DateTime get fetchedAt;/// Whether the data is older than [staleAfter] (D1).
 bool get isStale;/// Air quality, or null when unavailable.
 AirQuality? get airQuality;
/// Create a copy of WeatherBundle
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$WeatherBundleCopyWith<WeatherBundle> get copyWith => _$WeatherBundleCopyWithImpl<WeatherBundle>(this as WeatherBundle, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as WeatherBundle;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is WeatherBundle&&(identical(other.city, _this.city) || other.city == _this.city)&&(identical(other.current, _this.current) || other.current == _this.current)&&const DeepCollectionEquality().equals(other.hourly, _this.hourly)&&const DeepCollectionEquality().equals(other.daily, _this.daily)&&(identical(other.fetchedAt, _this.fetchedAt) || other.fetchedAt == _this.fetchedAt)&&(identical(other.isStale, _this.isStale) || other.isStale == _this.isStale)&&(identical(other.airQuality, _this.airQuality) || other.airQuality == _this.airQuality));
}


@override
int get hashCode {
  final _this = this as WeatherBundle;
  return Object.hash(runtimeType,_this.city,_this.current,const DeepCollectionEquality().hash(_this.hourly),const DeepCollectionEquality().hash(_this.daily),_this.fetchedAt,_this.isStale,_this.airQuality);
}

@override
String toString() {
  final _this = this as WeatherBundle;
  return 'WeatherBundle(city: ${_this.city}, current: ${_this.current}, hourly: ${_this.hourly}, daily: ${_this.daily}, fetchedAt: ${_this.fetchedAt}, isStale: ${_this.isStale}, airQuality: ${_this.airQuality})';
}


}

/// @nodoc
abstract mixin class $WeatherBundleCopyWith<$Res>  {
  factory $WeatherBundleCopyWith(WeatherBundle value, $Res Function(WeatherBundle) _then) = _$WeatherBundleCopyWithImpl;
@useResult
$Res call({
 City city, CurrentWeather current, List<ForecastSlot> hourly, List<DailyForecast> daily, DateTime fetchedAt, bool isStale, AirQuality? airQuality
});


$CityCopyWith<$Res> get city;$CurrentWeatherCopyWith<$Res> get current;$AirQualityCopyWith<$Res>? get airQuality;

}
/// @nodoc
class _$WeatherBundleCopyWithImpl<$Res>
    implements $WeatherBundleCopyWith<$Res> {
  _$WeatherBundleCopyWithImpl(this._self, this._then);

  final WeatherBundle _self;
  final $Res Function(WeatherBundle) _then;

/// Create a copy of WeatherBundle
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? city = null,Object? current = null,Object? hourly = null,Object? daily = null,Object? fetchedAt = null,Object? isStale = null,Object? airQuality = freezed,}) {
  return _then(WeatherBundle(
city: null == city ? _self.city : city // ignore: cast_nullable_to_non_nullable
as City,current: null == current ? _self.current : current // ignore: cast_nullable_to_non_nullable
as CurrentWeather,hourly: null == hourly ? _self.hourly : hourly // ignore: cast_nullable_to_non_nullable
as List<ForecastSlot>,daily: null == daily ? _self.daily : daily // ignore: cast_nullable_to_non_nullable
as List<DailyForecast>,fetchedAt: null == fetchedAt ? _self.fetchedAt : fetchedAt // ignore: cast_nullable_to_non_nullable
as DateTime,isStale: null == isStale ? _self.isStale : isStale // ignore: cast_nullable_to_non_nullable
as bool,airQuality: freezed == airQuality ? _self.airQuality : airQuality // ignore: cast_nullable_to_non_nullable
as AirQuality?,
  ));
}
/// Create a copy of WeatherBundle
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$CityCopyWith<$Res> get city {
  
  return $CityCopyWith<$Res>(_self.city, (value) {
    return _then(_self.copyWith(city: value));
  });
}/// Create a copy of WeatherBundle
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$CurrentWeatherCopyWith<$Res> get current {
  
  return $CurrentWeatherCopyWith<$Res>(_self.current, (value) {
    return _then(_self.copyWith(current: value));
  });
}/// Create a copy of WeatherBundle
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$AirQualityCopyWith<$Res>? get airQuality {
    if (_self.airQuality == null) {
    return null;
  }

  return $AirQualityCopyWith<$Res>(_self.airQuality!, (value) {
    return _then(_self.copyWith(airQuality: value));
  });
}
}



/// @nodoc


class _WeatherBundle extends WeatherBundle {
  const _WeatherBundle({required this.city, required this.current, required  List<ForecastSlot> hourly, required  List<DailyForecast> daily, required this.fetchedAt, required this.isStale, this.airQuality}): _hourly = hourly,_daily = daily,super._();
  

/// The place the weather is for.
@override final  City city;
/// Weather right now.
@override final  CurrentWeather current;
/// The next forecast slots after now, at most [hourlyCount].
 final  List<ForecastSlot> _hourly;
/// The next forecast slots after now, at most [hourlyCount].
@override List<ForecastSlot> get hourly {
  if (_hourly is EqualUnmodifiableListView) return _hourly;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_hourly);
}

/// Up to [dailyCount] days, built by the D5 aggregator.
 final  List<DailyForecast> _daily;
/// Up to [dailyCount] days, built by the D5 aggregator.
@override List<DailyForecast> get daily {
  if (_daily is EqualUnmodifiableListView) return _daily;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_daily);
}

/// When the data was fetched, in UTC.
@override final  DateTime fetchedAt;
/// Whether the data is older than [staleAfter] (D1).
@override final  bool isStale;
/// Air quality, or null when unavailable.
@override final  AirQuality? airQuality;

/// Create a copy of WeatherBundle
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$WeatherBundleCopyWith<_WeatherBundle> get copyWith => __$WeatherBundleCopyWithImpl<_WeatherBundle>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _WeatherBundle&&(identical(other.city, city) || other.city == city)&&(identical(other.current, current) || other.current == current)&&const DeepCollectionEquality().equals(other.hourly, _hourly)&&const DeepCollectionEquality().equals(other.daily, _daily)&&(identical(other.fetchedAt, fetchedAt) || other.fetchedAt == fetchedAt)&&(identical(other.isStale, isStale) || other.isStale == isStale)&&(identical(other.airQuality, airQuality) || other.airQuality == airQuality));
}


@override
int get hashCode {
    return Object.hash(runtimeType,city,current,const DeepCollectionEquality().hash(_hourly),const DeepCollectionEquality().hash(_daily),fetchedAt,isStale,airQuality);
}

@override
String toString() {
    return 'WeatherBundle(city: $city, current: $current, hourly: $hourly, daily: $daily, fetchedAt: $fetchedAt, isStale: $isStale, airQuality: $airQuality)';
}


}

/// @nodoc
abstract mixin class _$WeatherBundleCopyWith<$Res> implements $WeatherBundleCopyWith<$Res> {
  factory _$WeatherBundleCopyWith(_WeatherBundle value, $Res Function(_WeatherBundle) _then) = __$WeatherBundleCopyWithImpl;
@override @useResult
$Res call({
 City city, CurrentWeather current, List<ForecastSlot> hourly, List<DailyForecast> daily, DateTime fetchedAt, bool isStale, AirQuality? airQuality
});


@override $CityCopyWith<$Res> get city;@override $CurrentWeatherCopyWith<$Res> get current;@override $AirQualityCopyWith<$Res>? get airQuality;

}
/// @nodoc
class __$WeatherBundleCopyWithImpl<$Res>
    implements _$WeatherBundleCopyWith<$Res> {
  __$WeatherBundleCopyWithImpl(this._self, this._then);

  final _WeatherBundle _self;
  final $Res Function(_WeatherBundle) _then;

/// Create a copy of WeatherBundle
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? city = null,Object? current = null,Object? hourly = null,Object? daily = null,Object? fetchedAt = null,Object? isStale = null,Object? airQuality = freezed,}) {
  return _then(_WeatherBundle(
city: null == city ? _self.city : city // ignore: cast_nullable_to_non_nullable
as City,current: null == current ? _self.current : current // ignore: cast_nullable_to_non_nullable
as CurrentWeather,hourly: null == hourly ? _self._hourly : hourly // ignore: cast_nullable_to_non_nullable
as List<ForecastSlot>,daily: null == daily ? _self._daily : daily // ignore: cast_nullable_to_non_nullable
as List<DailyForecast>,fetchedAt: null == fetchedAt ? _self.fetchedAt : fetchedAt // ignore: cast_nullable_to_non_nullable
as DateTime,isStale: null == isStale ? _self.isStale : isStale // ignore: cast_nullable_to_non_nullable
as bool,airQuality: freezed == airQuality ? _self.airQuality : airQuality // ignore: cast_nullable_to_non_nullable
as AirQuality?,
  ));
}

/// Create a copy of WeatherBundle
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$CityCopyWith<$Res> get city {
  
  return $CityCopyWith<$Res>(_self.city, (value) {
    return _then(_self.copyWith(city: value));
  });
}/// Create a copy of WeatherBundle
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$CurrentWeatherCopyWith<$Res> get current {
  
  return $CurrentWeatherCopyWith<$Res>(_self.current, (value) {
    return _then(_self.copyWith(current: value));
  });
}/// Create a copy of WeatherBundle
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$AirQualityCopyWith<$Res>? get airQuality {
    if (_self.airQuality == null) {
    return null;
  }

  return $AirQualityCopyWith<$Res>(_self.airQuality!, (value) {
    return _then(_self.copyWith(airQuality: value));
  });
}
}

// dart format on
