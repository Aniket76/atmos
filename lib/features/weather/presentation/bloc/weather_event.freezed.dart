// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'weather_event.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$WeatherEvent {





@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is WeatherEvent);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'WeatherEvent()';
}


}

/// @nodoc
class $WeatherEventCopyWith<$Res>  {
$WeatherEventCopyWith(WeatherEvent _, $Res Function(WeatherEvent) __);
}



/// @nodoc


class WeatherRequested implements WeatherEvent {
  const WeatherRequested();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is WeatherRequested);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'WeatherEvent.requested()';
}


}




/// @nodoc


class WeatherRefreshed implements WeatherEvent {
  const WeatherRefreshed();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is WeatherRefreshed);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'WeatherEvent.refreshed()';
}


}




/// @nodoc


class WeatherLocationAccessRequested implements WeatherEvent {
  const WeatherLocationAccessRequested();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is WeatherLocationAccessRequested);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'WeatherEvent.locationAccessRequested()';
}


}




/// @nodoc


class WeatherHomeCityPicked implements WeatherEvent {
  const WeatherHomeCityPicked(this.city);
  

 final  City city;

/// Create a copy of WeatherEvent
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$WeatherHomeCityPickedCopyWith<WeatherHomeCityPicked> get copyWith => _$WeatherHomeCityPickedCopyWithImpl<WeatherHomeCityPicked>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is WeatherHomeCityPicked&&(identical(other.city, city) || other.city == city));
}


@override
int get hashCode {
    return Object.hash(runtimeType,city);
}

@override
String toString() {
    return 'WeatherEvent.homeCityPicked(city: $city)';
}


}

/// @nodoc
abstract mixin class $WeatherHomeCityPickedCopyWith<$Res> implements $WeatherEventCopyWith<$Res> {
  factory $WeatherHomeCityPickedCopyWith(WeatherHomeCityPicked value, $Res Function(WeatherHomeCityPicked) _then) = _$WeatherHomeCityPickedCopyWithImpl;
@useResult
$Res call({
 City city
});


$CityCopyWith<$Res> get city;

}
/// @nodoc
class _$WeatherHomeCityPickedCopyWithImpl<$Res>
    implements $WeatherHomeCityPickedCopyWith<$Res> {
  _$WeatherHomeCityPickedCopyWithImpl(this._self, this._then);

  final WeatherHomeCityPicked _self;
  final $Res Function(WeatherHomeCityPicked) _then;

/// Create a copy of WeatherEvent
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? city = null,}) {
  return _then(WeatherHomeCityPicked(
null == city ? _self.city : city // ignore: cast_nullable_to_non_nullable
as City,
  ));
}

/// Create a copy of WeatherEvent
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$CityCopyWith<$Res> get city {
  
  return $CityCopyWith<$Res>(_self.city, (value) {
    return _then(_self.copyWith(city: value));
  });
}
}

/// @nodoc


class WeatherAppSettingsRequested implements WeatherEvent {
  const WeatherAppSettingsRequested();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is WeatherAppSettingsRequested);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'WeatherEvent.appSettingsRequested()';
}


}




/// @nodoc


class WeatherLocationSettingsRequested implements WeatherEvent {
  const WeatherLocationSettingsRequested();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is WeatherLocationSettingsRequested);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'WeatherEvent.locationSettingsRequested()';
}


}




// dart format on
