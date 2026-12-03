// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'favorite_city.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$FavoriteCity {

/// The saved place.
 City get city;/// Position in the user's list, 0 first.
 int get sortOrder;/// When the city was saved, in UTC.
 DateTime get addedAt;
/// Create a copy of FavoriteCity
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$FavoriteCityCopyWith<FavoriteCity> get copyWith => _$FavoriteCityCopyWithImpl<FavoriteCity>(this as FavoriteCity, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as FavoriteCity;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is FavoriteCity&&(identical(other.city, _this.city) || other.city == _this.city)&&(identical(other.sortOrder, _this.sortOrder) || other.sortOrder == _this.sortOrder)&&(identical(other.addedAt, _this.addedAt) || other.addedAt == _this.addedAt));
}


@override
int get hashCode {
  final _this = this as FavoriteCity;
  return Object.hash(runtimeType,_this.city,_this.sortOrder,_this.addedAt);
}

@override
String toString() {
  final _this = this as FavoriteCity;
  return 'FavoriteCity(city: ${_this.city}, sortOrder: ${_this.sortOrder}, addedAt: ${_this.addedAt})';
}


}

/// @nodoc
abstract mixin class $FavoriteCityCopyWith<$Res>  {
  factory $FavoriteCityCopyWith(FavoriteCity value, $Res Function(FavoriteCity) _then) = _$FavoriteCityCopyWithImpl;
@useResult
$Res call({
 City city, int sortOrder, DateTime addedAt
});


$CityCopyWith<$Res> get city;

}
/// @nodoc
class _$FavoriteCityCopyWithImpl<$Res>
    implements $FavoriteCityCopyWith<$Res> {
  _$FavoriteCityCopyWithImpl(this._self, this._then);

  final FavoriteCity _self;
  final $Res Function(FavoriteCity) _then;

/// Create a copy of FavoriteCity
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? city = null,Object? sortOrder = null,Object? addedAt = null,}) {
  return _then(FavoriteCity(
city: null == city ? _self.city : city // ignore: cast_nullable_to_non_nullable
as City,sortOrder: null == sortOrder ? _self.sortOrder : sortOrder // ignore: cast_nullable_to_non_nullable
as int,addedAt: null == addedAt ? _self.addedAt : addedAt // ignore: cast_nullable_to_non_nullable
as DateTime,
  ));
}
/// Create a copy of FavoriteCity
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


class _FavoriteCity implements FavoriteCity {
  const _FavoriteCity({required this.city, required this.sortOrder, required this.addedAt});
  

/// The saved place.
@override final  City city;
/// Position in the user's list, 0 first.
@override final  int sortOrder;
/// When the city was saved, in UTC.
@override final  DateTime addedAt;

/// Create a copy of FavoriteCity
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$FavoriteCityCopyWith<_FavoriteCity> get copyWith => __$FavoriteCityCopyWithImpl<_FavoriteCity>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _FavoriteCity&&(identical(other.city, city) || other.city == city)&&(identical(other.sortOrder, sortOrder) || other.sortOrder == sortOrder)&&(identical(other.addedAt, addedAt) || other.addedAt == addedAt));
}


@override
int get hashCode {
    return Object.hash(runtimeType,city,sortOrder,addedAt);
}

@override
String toString() {
    return 'FavoriteCity(city: $city, sortOrder: $sortOrder, addedAt: $addedAt)';
}


}

/// @nodoc
abstract mixin class _$FavoriteCityCopyWith<$Res> implements $FavoriteCityCopyWith<$Res> {
  factory _$FavoriteCityCopyWith(_FavoriteCity value, $Res Function(_FavoriteCity) _then) = __$FavoriteCityCopyWithImpl;
@override @useResult
$Res call({
 City city, int sortOrder, DateTime addedAt
});


@override $CityCopyWith<$Res> get city;

}
/// @nodoc
class __$FavoriteCityCopyWithImpl<$Res>
    implements _$FavoriteCityCopyWith<$Res> {
  __$FavoriteCityCopyWithImpl(this._self, this._then);

  final _FavoriteCity _self;
  final $Res Function(_FavoriteCity) _then;

/// Create a copy of FavoriteCity
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? city = null,Object? sortOrder = null,Object? addedAt = null,}) {
  return _then(_FavoriteCity(
city: null == city ? _self.city : city // ignore: cast_nullable_to_non_nullable
as City,sortOrder: null == sortOrder ? _self.sortOrder : sortOrder // ignore: cast_nullable_to_non_nullable
as int,addedAt: null == addedAt ? _self.addedAt : addedAt // ignore: cast_nullable_to_non_nullable
as DateTime,
  ));
}

/// Create a copy of FavoriteCity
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
