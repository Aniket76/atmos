// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'location_source.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$LocationSource {





@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is LocationSource);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'LocationSource()';
}


}

/// @nodoc
class $LocationSourceCopyWith<$Res>  {
$LocationSourceCopyWith(LocationSource _, $Res Function(LocationSource) __);
}



/// @nodoc


class DeviceLocation implements LocationSource {
  const DeviceLocation(this.coordinates);
  

 final  Coordinates coordinates;

/// Create a copy of LocationSource
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$DeviceLocationCopyWith<DeviceLocation> get copyWith => _$DeviceLocationCopyWithImpl<DeviceLocation>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is DeviceLocation&&(identical(other.coordinates, coordinates) || other.coordinates == coordinates));
}


@override
int get hashCode {
    return Object.hash(runtimeType,coordinates);
}

@override
String toString() {
    return 'LocationSource.device(coordinates: $coordinates)';
}


}

/// @nodoc
abstract mixin class $DeviceLocationCopyWith<$Res> implements $LocationSourceCopyWith<$Res> {
  factory $DeviceLocationCopyWith(DeviceLocation value, $Res Function(DeviceLocation) _then) = _$DeviceLocationCopyWithImpl;
@useResult
$Res call({
 Coordinates coordinates
});


$CoordinatesCopyWith<$Res> get coordinates;

}
/// @nodoc
class _$DeviceLocationCopyWithImpl<$Res>
    implements $DeviceLocationCopyWith<$Res> {
  _$DeviceLocationCopyWithImpl(this._self, this._then);

  final DeviceLocation _self;
  final $Res Function(DeviceLocation) _then;

/// Create a copy of LocationSource
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? coordinates = null,}) {
  return _then(DeviceLocation(
null == coordinates ? _self.coordinates : coordinates // ignore: cast_nullable_to_non_nullable
as Coordinates,
  ));
}

/// Create a copy of LocationSource
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$CoordinatesCopyWith<$Res> get coordinates {
  
  return $CoordinatesCopyWith<$Res>(_self.coordinates, (value) {
    return _then(_self.copyWith(coordinates: value));
  });
}
}

/// @nodoc


class HomeCityLocation implements LocationSource {
  const HomeCityLocation(this.city);
  

 final  City city;

/// Create a copy of LocationSource
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$HomeCityLocationCopyWith<HomeCityLocation> get copyWith => _$HomeCityLocationCopyWithImpl<HomeCityLocation>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is HomeCityLocation&&(identical(other.city, city) || other.city == city));
}


@override
int get hashCode {
    return Object.hash(runtimeType,city);
}

@override
String toString() {
    return 'LocationSource.homeCity(city: $city)';
}


}

/// @nodoc
abstract mixin class $HomeCityLocationCopyWith<$Res> implements $LocationSourceCopyWith<$Res> {
  factory $HomeCityLocationCopyWith(HomeCityLocation value, $Res Function(HomeCityLocation) _then) = _$HomeCityLocationCopyWithImpl;
@useResult
$Res call({
 City city
});


$CityCopyWith<$Res> get city;

}
/// @nodoc
class _$HomeCityLocationCopyWithImpl<$Res>
    implements $HomeCityLocationCopyWith<$Res> {
  _$HomeCityLocationCopyWithImpl(this._self, this._then);

  final HomeCityLocation _self;
  final $Res Function(HomeCityLocation) _then;

/// Create a copy of LocationSource
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? city = null,}) {
  return _then(HomeCityLocation(
null == city ? _self.city : city // ignore: cast_nullable_to_non_nullable
as City,
  ));
}

/// Create a copy of LocationSource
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


class NoLocation implements LocationSource {
  const NoLocation();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is NoLocation);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'LocationSource.none()';
}


}




// dart format on
