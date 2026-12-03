// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'favorite_item.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$FavoriteItem {

/// The saved city and its place in the list.
 FavoriteCity get favorite;/// Cached or fetched weather, or null when there is none.
 WeatherBundle? get weather;/// Whether a fetch for this city is running.
 bool get isLoading;/// Why the last refresh failed, or null.
 Failure? get refreshFailure;
/// Create a copy of FavoriteItem
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$FavoriteItemCopyWith<FavoriteItem> get copyWith => _$FavoriteItemCopyWithImpl<FavoriteItem>(this as FavoriteItem, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as FavoriteItem;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is FavoriteItem&&(identical(other.favorite, _this.favorite) || other.favorite == _this.favorite)&&(identical(other.weather, _this.weather) || other.weather == _this.weather)&&(identical(other.isLoading, _this.isLoading) || other.isLoading == _this.isLoading)&&(identical(other.refreshFailure, _this.refreshFailure) || other.refreshFailure == _this.refreshFailure));
}


@override
int get hashCode {
  final _this = this as FavoriteItem;
  return Object.hash(runtimeType,_this.favorite,_this.weather,_this.isLoading,_this.refreshFailure);
}

@override
String toString() {
  final _this = this as FavoriteItem;
  return 'FavoriteItem(favorite: ${_this.favorite}, weather: ${_this.weather}, isLoading: ${_this.isLoading}, refreshFailure: ${_this.refreshFailure})';
}


}

/// @nodoc
abstract mixin class $FavoriteItemCopyWith<$Res>  {
  factory $FavoriteItemCopyWith(FavoriteItem value, $Res Function(FavoriteItem) _then) = _$FavoriteItemCopyWithImpl;
@useResult
$Res call({
 FavoriteCity favorite, WeatherBundle? weather, bool isLoading, Failure? refreshFailure
});


$FavoriteCityCopyWith<$Res> get favorite;$WeatherBundleCopyWith<$Res>? get weather;$FailureCopyWith<$Res>? get refreshFailure;

}
/// @nodoc
class _$FavoriteItemCopyWithImpl<$Res>
    implements $FavoriteItemCopyWith<$Res> {
  _$FavoriteItemCopyWithImpl(this._self, this._then);

  final FavoriteItem _self;
  final $Res Function(FavoriteItem) _then;

/// Create a copy of FavoriteItem
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? favorite = null,Object? weather = freezed,Object? isLoading = null,Object? refreshFailure = freezed,}) {
  return _then(FavoriteItem(
favorite: null == favorite ? _self.favorite : favorite // ignore: cast_nullable_to_non_nullable
as FavoriteCity,weather: freezed == weather ? _self.weather : weather // ignore: cast_nullable_to_non_nullable
as WeatherBundle?,isLoading: null == isLoading ? _self.isLoading : isLoading // ignore: cast_nullable_to_non_nullable
as bool,refreshFailure: freezed == refreshFailure ? _self.refreshFailure : refreshFailure // ignore: cast_nullable_to_non_nullable
as Failure?,
  ));
}
/// Create a copy of FavoriteItem
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$FavoriteCityCopyWith<$Res> get favorite {
  
  return $FavoriteCityCopyWith<$Res>(_self.favorite, (value) {
    return _then(_self.copyWith(favorite: value));
  });
}/// Create a copy of FavoriteItem
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$WeatherBundleCopyWith<$Res>? get weather {
    if (_self.weather == null) {
    return null;
  }

  return $WeatherBundleCopyWith<$Res>(_self.weather!, (value) {
    return _then(_self.copyWith(weather: value));
  });
}/// Create a copy of FavoriteItem
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$FailureCopyWith<$Res>? get refreshFailure {
    if (_self.refreshFailure == null) {
    return null;
  }

  return $FailureCopyWith<$Res>(_self.refreshFailure!, (value) {
    return _then(_self.copyWith(refreshFailure: value));
  });
}
}



/// @nodoc


class _FavoriteItem extends FavoriteItem {
  const _FavoriteItem({required this.favorite, this.weather, this.isLoading = false, this.refreshFailure}): super._();
  

/// The saved city and its place in the list.
@override final  FavoriteCity favorite;
/// Cached or fetched weather, or null when there is none.
@override final  WeatherBundle? weather;
/// Whether a fetch for this city is running.
@override@JsonKey() final  bool isLoading;
/// Why the last refresh failed, or null.
@override final  Failure? refreshFailure;

/// Create a copy of FavoriteItem
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$FavoriteItemCopyWith<_FavoriteItem> get copyWith => __$FavoriteItemCopyWithImpl<_FavoriteItem>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _FavoriteItem&&(identical(other.favorite, favorite) || other.favorite == favorite)&&(identical(other.weather, weather) || other.weather == weather)&&(identical(other.isLoading, isLoading) || other.isLoading == isLoading)&&(identical(other.refreshFailure, refreshFailure) || other.refreshFailure == refreshFailure));
}


@override
int get hashCode {
    return Object.hash(runtimeType,favorite,weather,isLoading,refreshFailure);
}

@override
String toString() {
    return 'FavoriteItem(favorite: $favorite, weather: $weather, isLoading: $isLoading, refreshFailure: $refreshFailure)';
}


}

/// @nodoc
abstract mixin class _$FavoriteItemCopyWith<$Res> implements $FavoriteItemCopyWith<$Res> {
  factory _$FavoriteItemCopyWith(_FavoriteItem value, $Res Function(_FavoriteItem) _then) = __$FavoriteItemCopyWithImpl;
@override @useResult
$Res call({
 FavoriteCity favorite, WeatherBundle? weather, bool isLoading, Failure? refreshFailure
});


@override $FavoriteCityCopyWith<$Res> get favorite;@override $WeatherBundleCopyWith<$Res>? get weather;@override $FailureCopyWith<$Res>? get refreshFailure;

}
/// @nodoc
class __$FavoriteItemCopyWithImpl<$Res>
    implements _$FavoriteItemCopyWith<$Res> {
  __$FavoriteItemCopyWithImpl(this._self, this._then);

  final _FavoriteItem _self;
  final $Res Function(_FavoriteItem) _then;

/// Create a copy of FavoriteItem
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? favorite = null,Object? weather = freezed,Object? isLoading = null,Object? refreshFailure = freezed,}) {
  return _then(_FavoriteItem(
favorite: null == favorite ? _self.favorite : favorite // ignore: cast_nullable_to_non_nullable
as FavoriteCity,weather: freezed == weather ? _self.weather : weather // ignore: cast_nullable_to_non_nullable
as WeatherBundle?,isLoading: null == isLoading ? _self.isLoading : isLoading // ignore: cast_nullable_to_non_nullable
as bool,refreshFailure: freezed == refreshFailure ? _self.refreshFailure : refreshFailure // ignore: cast_nullable_to_non_nullable
as Failure?,
  ));
}

/// Create a copy of FavoriteItem
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$FavoriteCityCopyWith<$Res> get favorite {
  
  return $FavoriteCityCopyWith<$Res>(_self.favorite, (value) {
    return _then(_self.copyWith(favorite: value));
  });
}/// Create a copy of FavoriteItem
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$WeatherBundleCopyWith<$Res>? get weather {
    if (_self.weather == null) {
    return null;
  }

  return $WeatherBundleCopyWith<$Res>(_self.weather!, (value) {
    return _then(_self.copyWith(weather: value));
  });
}/// Create a copy of FavoriteItem
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$FailureCopyWith<$Res>? get refreshFailure {
    if (_self.refreshFailure == null) {
    return null;
  }

  return $FailureCopyWith<$Res>(_self.refreshFailure!, (value) {
    return _then(_self.copyWith(refreshFailure: value));
  });
}
}

// dart format on
