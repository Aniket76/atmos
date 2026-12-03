// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'weather_target.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$WeatherTarget {





@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is WeatherTarget);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'WeatherTarget()';
}


}

/// @nodoc
class $WeatherTargetCopyWith<$Res>  {
$WeatherTargetCopyWith(WeatherTarget _, $Res Function(WeatherTarget) __);
}



/// @nodoc


class CurrentLocationTarget implements WeatherTarget {
  const CurrentLocationTarget();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is CurrentLocationTarget);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'WeatherTarget.currentLocation()';
}


}




/// @nodoc


class CityTarget implements WeatherTarget {
  const CityTarget(this.city);
  

 final  City city;

/// Create a copy of WeatherTarget
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$CityTargetCopyWith<CityTarget> get copyWith => _$CityTargetCopyWithImpl<CityTarget>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is CityTarget&&(identical(other.city, city) || other.city == city));
}


@override
int get hashCode {
    return Object.hash(runtimeType,city);
}

@override
String toString() {
    return 'WeatherTarget.city(city: $city)';
}


}

/// @nodoc
abstract mixin class $CityTargetCopyWith<$Res> implements $WeatherTargetCopyWith<$Res> {
  factory $CityTargetCopyWith(CityTarget value, $Res Function(CityTarget) _then) = _$CityTargetCopyWithImpl;
@useResult
$Res call({
 City city
});


$CityCopyWith<$Res> get city;

}
/// @nodoc
class _$CityTargetCopyWithImpl<$Res>
    implements $CityTargetCopyWith<$Res> {
  _$CityTargetCopyWithImpl(this._self, this._then);

  final CityTarget _self;
  final $Res Function(CityTarget) _then;

/// Create a copy of WeatherTarget
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? city = null,}) {
  return _then(CityTarget(
null == city ? _self.city : city // ignore: cast_nullable_to_non_nullable
as City,
  ));
}

/// Create a copy of WeatherTarget
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$CityCopyWith<$Res> get city {
  
  return $CityCopyWith<$Res>(_self.city, (value) {
    return _then(_self.copyWith(city: value));
  });
}
}

// dart format on
