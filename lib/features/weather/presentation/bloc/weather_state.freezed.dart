// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'weather_state.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$WeatherState {





@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is WeatherState);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'WeatherState()';
}


}

/// @nodoc
class $WeatherStateCopyWith<$Res>  {
$WeatherStateCopyWith(WeatherState _, $Res Function(WeatherState) __);
}



/// @nodoc


class WeatherInitial implements WeatherState {
  const WeatherInitial();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is WeatherInitial);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'WeatherState.initial()';
}


}




/// @nodoc


class WeatherLoading implements WeatherState {
  const WeatherLoading();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is WeatherLoading);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'WeatherState.loading()';
}


}




/// @nodoc


class WeatherLoaded implements WeatherState {
  const WeatherLoaded({required this.bundle, required this.now, this.isRefreshing = false, this.refreshFailure});
  

/// The weather on screen.
 final  WeatherBundle bundle;
/// The moment this state was built, so widgets stay pure about time.
 final  DateTime now;
/// A fetch is running behind the content.
@JsonKey() final  bool isRefreshing;
/// Why the last refresh failed. The content stays on screen.
 final  Failure? refreshFailure;

/// Create a copy of WeatherState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$WeatherLoadedCopyWith<WeatherLoaded> get copyWith => _$WeatherLoadedCopyWithImpl<WeatherLoaded>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is WeatherLoaded&&(identical(other.bundle, bundle) || other.bundle == bundle)&&(identical(other.now, now) || other.now == now)&&(identical(other.isRefreshing, isRefreshing) || other.isRefreshing == isRefreshing)&&(identical(other.refreshFailure, refreshFailure) || other.refreshFailure == refreshFailure));
}


@override
int get hashCode {
    return Object.hash(runtimeType,bundle,now,isRefreshing,refreshFailure);
}

@override
String toString() {
    return 'WeatherState.loaded(bundle: $bundle, now: $now, isRefreshing: $isRefreshing, refreshFailure: $refreshFailure)';
}


}

/// @nodoc
abstract mixin class $WeatherLoadedCopyWith<$Res> implements $WeatherStateCopyWith<$Res> {
  factory $WeatherLoadedCopyWith(WeatherLoaded value, $Res Function(WeatherLoaded) _then) = _$WeatherLoadedCopyWithImpl;
@useResult
$Res call({
 WeatherBundle bundle, DateTime now, bool isRefreshing, Failure? refreshFailure
});


$WeatherBundleCopyWith<$Res> get bundle;$FailureCopyWith<$Res>? get refreshFailure;

}
/// @nodoc
class _$WeatherLoadedCopyWithImpl<$Res>
    implements $WeatherLoadedCopyWith<$Res> {
  _$WeatherLoadedCopyWithImpl(this._self, this._then);

  final WeatherLoaded _self;
  final $Res Function(WeatherLoaded) _then;

/// Create a copy of WeatherState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? bundle = null,Object? now = null,Object? isRefreshing = null,Object? refreshFailure = freezed,}) {
  return _then(WeatherLoaded(
bundle: null == bundle ? _self.bundle : bundle // ignore: cast_nullable_to_non_nullable
as WeatherBundle,now: null == now ? _self.now : now // ignore: cast_nullable_to_non_nullable
as DateTime,isRefreshing: null == isRefreshing ? _self.isRefreshing : isRefreshing // ignore: cast_nullable_to_non_nullable
as bool,refreshFailure: freezed == refreshFailure ? _self.refreshFailure : refreshFailure // ignore: cast_nullable_to_non_nullable
as Failure?,
  ));
}

/// Create a copy of WeatherState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$WeatherBundleCopyWith<$Res> get bundle {
  
  return $WeatherBundleCopyWith<$Res>(_self.bundle, (value) {
    return _then(_self.copyWith(bundle: value));
  });
}/// Create a copy of WeatherState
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


class WeatherNoLocation implements WeatherState {
  const WeatherNoLocation({this.isRequesting = false, this.blockedBy});
  

/// The permission dialog is open.
@JsonKey() final  bool isRequesting;
/// Set to `LocationPermanentlyDeniedFailure` or
/// `LocationServiceDisabledFailure` when only system settings can help.
 final  Failure? blockedBy;

/// Create a copy of WeatherState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$WeatherNoLocationCopyWith<WeatherNoLocation> get copyWith => _$WeatherNoLocationCopyWithImpl<WeatherNoLocation>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is WeatherNoLocation&&(identical(other.isRequesting, isRequesting) || other.isRequesting == isRequesting)&&(identical(other.blockedBy, blockedBy) || other.blockedBy == blockedBy));
}


@override
int get hashCode {
    return Object.hash(runtimeType,isRequesting,blockedBy);
}

@override
String toString() {
    return 'WeatherState.noLocation(isRequesting: $isRequesting, blockedBy: $blockedBy)';
}


}

/// @nodoc
abstract mixin class $WeatherNoLocationCopyWith<$Res> implements $WeatherStateCopyWith<$Res> {
  factory $WeatherNoLocationCopyWith(WeatherNoLocation value, $Res Function(WeatherNoLocation) _then) = _$WeatherNoLocationCopyWithImpl;
@useResult
$Res call({
 bool isRequesting, Failure? blockedBy
});


$FailureCopyWith<$Res>? get blockedBy;

}
/// @nodoc
class _$WeatherNoLocationCopyWithImpl<$Res>
    implements $WeatherNoLocationCopyWith<$Res> {
  _$WeatherNoLocationCopyWithImpl(this._self, this._then);

  final WeatherNoLocation _self;
  final $Res Function(WeatherNoLocation) _then;

/// Create a copy of WeatherState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? isRequesting = null,Object? blockedBy = freezed,}) {
  return _then(WeatherNoLocation(
isRequesting: null == isRequesting ? _self.isRequesting : isRequesting // ignore: cast_nullable_to_non_nullable
as bool,blockedBy: freezed == blockedBy ? _self.blockedBy : blockedBy // ignore: cast_nullable_to_non_nullable
as Failure?,
  ));
}

/// Create a copy of WeatherState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$FailureCopyWith<$Res>? get blockedBy {
    if (_self.blockedBy == null) {
    return null;
  }

  return $FailureCopyWith<$Res>(_self.blockedBy!, (value) {
    return _then(_self.copyWith(blockedBy: value));
  });
}
}

/// @nodoc


class WeatherError implements WeatherState {
  const WeatherError(this.failure);
  

 final  Failure failure;

/// Create a copy of WeatherState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$WeatherErrorCopyWith<WeatherError> get copyWith => _$WeatherErrorCopyWithImpl<WeatherError>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is WeatherError&&(identical(other.failure, failure) || other.failure == failure));
}


@override
int get hashCode {
    return Object.hash(runtimeType,failure);
}

@override
String toString() {
    return 'WeatherState.error(failure: $failure)';
}


}

/// @nodoc
abstract mixin class $WeatherErrorCopyWith<$Res> implements $WeatherStateCopyWith<$Res> {
  factory $WeatherErrorCopyWith(WeatherError value, $Res Function(WeatherError) _then) = _$WeatherErrorCopyWithImpl;
@useResult
$Res call({
 Failure failure
});


$FailureCopyWith<$Res> get failure;

}
/// @nodoc
class _$WeatherErrorCopyWithImpl<$Res>
    implements $WeatherErrorCopyWith<$Res> {
  _$WeatherErrorCopyWithImpl(this._self, this._then);

  final WeatherError _self;
  final $Res Function(WeatherError) _then;

/// Create a copy of WeatherState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? failure = null,}) {
  return _then(WeatherError(
null == failure ? _self.failure : failure // ignore: cast_nullable_to_non_nullable
as Failure,
  ));
}

/// Create a copy of WeatherState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$FailureCopyWith<$Res> get failure {
  
  return $FailureCopyWith<$Res>(_self.failure, (value) {
    return _then(_self.copyWith(failure: value));
  });
}
}

// dart format on
