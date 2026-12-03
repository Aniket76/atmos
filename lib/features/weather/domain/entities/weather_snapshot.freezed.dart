// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'weather_snapshot.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$WeatherSnapshot {

/// The place the weather is for.
 City get city;/// Weather right now.
 CurrentWeather get current;/// Every 3-hour slot the API returned, in UTC.
 List<ForecastSlot> get forecast;/// When the data was fetched, in UTC.
 DateTime get fetchedAt;/// Air quality, or null when it could not be fetched.
 AirQuality? get airQuality;
/// Create a copy of WeatherSnapshot
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$WeatherSnapshotCopyWith<WeatherSnapshot> get copyWith => _$WeatherSnapshotCopyWithImpl<WeatherSnapshot>(this as WeatherSnapshot, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as WeatherSnapshot;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is WeatherSnapshot&&(identical(other.city, _this.city) || other.city == _this.city)&&(identical(other.current, _this.current) || other.current == _this.current)&&const DeepCollectionEquality().equals(other.forecast, _this.forecast)&&(identical(other.fetchedAt, _this.fetchedAt) || other.fetchedAt == _this.fetchedAt)&&(identical(other.airQuality, _this.airQuality) || other.airQuality == _this.airQuality));
}


@override
int get hashCode {
  final _this = this as WeatherSnapshot;
  return Object.hash(runtimeType,_this.city,_this.current,const DeepCollectionEquality().hash(_this.forecast),_this.fetchedAt,_this.airQuality);
}

@override
String toString() {
  final _this = this as WeatherSnapshot;
  return 'WeatherSnapshot(city: ${_this.city}, current: ${_this.current}, forecast: ${_this.forecast}, fetchedAt: ${_this.fetchedAt}, airQuality: ${_this.airQuality})';
}


}

/// @nodoc
abstract mixin class $WeatherSnapshotCopyWith<$Res>  {
  factory $WeatherSnapshotCopyWith(WeatherSnapshot value, $Res Function(WeatherSnapshot) _then) = _$WeatherSnapshotCopyWithImpl;
@useResult
$Res call({
 City city, CurrentWeather current, List<ForecastSlot> forecast, DateTime fetchedAt, AirQuality? airQuality
});


$CityCopyWith<$Res> get city;$CurrentWeatherCopyWith<$Res> get current;$AirQualityCopyWith<$Res>? get airQuality;

}
/// @nodoc
class _$WeatherSnapshotCopyWithImpl<$Res>
    implements $WeatherSnapshotCopyWith<$Res> {
  _$WeatherSnapshotCopyWithImpl(this._self, this._then);

  final WeatherSnapshot _self;
  final $Res Function(WeatherSnapshot) _then;

/// Create a copy of WeatherSnapshot
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? city = null,Object? current = null,Object? forecast = null,Object? fetchedAt = null,Object? airQuality = freezed,}) {
  return _then(WeatherSnapshot(
city: null == city ? _self.city : city // ignore: cast_nullable_to_non_nullable
as City,current: null == current ? _self.current : current // ignore: cast_nullable_to_non_nullable
as CurrentWeather,forecast: null == forecast ? _self.forecast : forecast // ignore: cast_nullable_to_non_nullable
as List<ForecastSlot>,fetchedAt: null == fetchedAt ? _self.fetchedAt : fetchedAt // ignore: cast_nullable_to_non_nullable
as DateTime,airQuality: freezed == airQuality ? _self.airQuality : airQuality // ignore: cast_nullable_to_non_nullable
as AirQuality?,
  ));
}
/// Create a copy of WeatherSnapshot
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$CityCopyWith<$Res> get city {
  
  return $CityCopyWith<$Res>(_self.city, (value) {
    return _then(_self.copyWith(city: value));
  });
}/// Create a copy of WeatherSnapshot
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$CurrentWeatherCopyWith<$Res> get current {
  
  return $CurrentWeatherCopyWith<$Res>(_self.current, (value) {
    return _then(_self.copyWith(current: value));
  });
}/// Create a copy of WeatherSnapshot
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


class _WeatherSnapshot implements WeatherSnapshot {
  const _WeatherSnapshot({required this.city, required this.current, required  List<ForecastSlot> forecast, required this.fetchedAt, this.airQuality}): _forecast = forecast;
  

/// The place the weather is for.
@override final  City city;
/// Weather right now.
@override final  CurrentWeather current;
/// Every 3-hour slot the API returned, in UTC.
 final  List<ForecastSlot> _forecast;
/// Every 3-hour slot the API returned, in UTC.
@override List<ForecastSlot> get forecast {
  if (_forecast is EqualUnmodifiableListView) return _forecast;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_forecast);
}

/// When the data was fetched, in UTC.
@override final  DateTime fetchedAt;
/// Air quality, or null when it could not be fetched.
@override final  AirQuality? airQuality;

/// Create a copy of WeatherSnapshot
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$WeatherSnapshotCopyWith<_WeatherSnapshot> get copyWith => __$WeatherSnapshotCopyWithImpl<_WeatherSnapshot>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _WeatherSnapshot&&(identical(other.city, city) || other.city == city)&&(identical(other.current, current) || other.current == current)&&const DeepCollectionEquality().equals(other.forecast, _forecast)&&(identical(other.fetchedAt, fetchedAt) || other.fetchedAt == fetchedAt)&&(identical(other.airQuality, airQuality) || other.airQuality == airQuality));
}


@override
int get hashCode {
    return Object.hash(runtimeType,city,current,const DeepCollectionEquality().hash(_forecast),fetchedAt,airQuality);
}

@override
String toString() {
    return 'WeatherSnapshot(city: $city, current: $current, forecast: $forecast, fetchedAt: $fetchedAt, airQuality: $airQuality)';
}


}

/// @nodoc
abstract mixin class _$WeatherSnapshotCopyWith<$Res> implements $WeatherSnapshotCopyWith<$Res> {
  factory _$WeatherSnapshotCopyWith(_WeatherSnapshot value, $Res Function(_WeatherSnapshot) _then) = __$WeatherSnapshotCopyWithImpl;
@override @useResult
$Res call({
 City city, CurrentWeather current, List<ForecastSlot> forecast, DateTime fetchedAt, AirQuality? airQuality
});


@override $CityCopyWith<$Res> get city;@override $CurrentWeatherCopyWith<$Res> get current;@override $AirQualityCopyWith<$Res>? get airQuality;

}
/// @nodoc
class __$WeatherSnapshotCopyWithImpl<$Res>
    implements _$WeatherSnapshotCopyWith<$Res> {
  __$WeatherSnapshotCopyWithImpl(this._self, this._then);

  final _WeatherSnapshot _self;
  final $Res Function(_WeatherSnapshot) _then;

/// Create a copy of WeatherSnapshot
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? city = null,Object? current = null,Object? forecast = null,Object? fetchedAt = null,Object? airQuality = freezed,}) {
  return _then(_WeatherSnapshot(
city: null == city ? _self.city : city // ignore: cast_nullable_to_non_nullable
as City,current: null == current ? _self.current : current // ignore: cast_nullable_to_non_nullable
as CurrentWeather,forecast: null == forecast ? _self._forecast : forecast // ignore: cast_nullable_to_non_nullable
as List<ForecastSlot>,fetchedAt: null == fetchedAt ? _self.fetchedAt : fetchedAt // ignore: cast_nullable_to_non_nullable
as DateTime,airQuality: freezed == airQuality ? _self.airQuality : airQuality // ignore: cast_nullable_to_non_nullable
as AirQuality?,
  ));
}

/// Create a copy of WeatherSnapshot
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$CityCopyWith<$Res> get city {
  
  return $CityCopyWith<$Res>(_self.city, (value) {
    return _then(_self.copyWith(city: value));
  });
}/// Create a copy of WeatherSnapshot
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$CurrentWeatherCopyWith<$Res> get current {
  
  return $CurrentWeatherCopyWith<$Res>(_self.current, (value) {
    return _then(_self.copyWith(current: value));
  });
}/// Create a copy of WeatherSnapshot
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
