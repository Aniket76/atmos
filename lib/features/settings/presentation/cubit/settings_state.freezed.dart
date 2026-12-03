// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'settings_state.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$SettingsNotice {





@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is SettingsNotice);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'SettingsNotice()';
}


}

/// @nodoc
class $SettingsNoticeCopyWith<$Res>  {
$SettingsNoticeCopyWith(SettingsNotice _, $Res Function(SettingsNotice) __);
}



/// @nodoc


class SettingsCacheClearedNotice implements SettingsNotice {
  const SettingsCacheClearedNotice();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is SettingsCacheClearedNotice);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'SettingsNotice.cacheCleared()';
}


}




/// @nodoc


class SettingsFailedNotice implements SettingsNotice {
  const SettingsFailedNotice(this.failure);
  

 final  Failure failure;

/// Create a copy of SettingsNotice
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$SettingsFailedNoticeCopyWith<SettingsFailedNotice> get copyWith => _$SettingsFailedNoticeCopyWithImpl<SettingsFailedNotice>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is SettingsFailedNotice&&(identical(other.failure, failure) || other.failure == failure));
}


@override
int get hashCode {
    return Object.hash(runtimeType,failure);
}

@override
String toString() {
    return 'SettingsNotice.failed(failure: $failure)';
}


}

/// @nodoc
abstract mixin class $SettingsFailedNoticeCopyWith<$Res> implements $SettingsNoticeCopyWith<$Res> {
  factory $SettingsFailedNoticeCopyWith(SettingsFailedNotice value, $Res Function(SettingsFailedNotice) _then) = _$SettingsFailedNoticeCopyWithImpl;
@useResult
$Res call({
 Failure failure
});


$FailureCopyWith<$Res> get failure;

}
/// @nodoc
class _$SettingsFailedNoticeCopyWithImpl<$Res>
    implements $SettingsFailedNoticeCopyWith<$Res> {
  _$SettingsFailedNoticeCopyWithImpl(this._self, this._then);

  final SettingsFailedNotice _self;
  final $Res Function(SettingsFailedNotice) _then;

/// Create a copy of SettingsNotice
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? failure = null,}) {
  return _then(SettingsFailedNotice(
null == failure ? _self.failure : failure // ignore: cast_nullable_to_non_nullable
as Failure,
  ));
}

/// Create a copy of SettingsNotice
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$FailureCopyWith<$Res> get failure {
  
  return $FailureCopyWith<$Res>(_self.failure, (value) {
    return _then(_self.copyWith(failure: value));
  });
}
}

/// @nodoc
mixin _$SettingsState {

/// The saved home city, or null when none is saved or it can't be read.
 City? get homeCity;/// False until the first read, so the tile doesn't flash "Not set".
 bool get isHomeCityLoaded;/// Whether Clear cache is running; a second request is ignored.
 bool get isClearingCache;/// Feedback to show once, or null. Cleared on the next emission.
 SettingsNotice? get notice;
/// Create a copy of SettingsState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$SettingsStateCopyWith<SettingsState> get copyWith => _$SettingsStateCopyWithImpl<SettingsState>(this as SettingsState, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as SettingsState;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is SettingsState&&(identical(other.homeCity, _this.homeCity) || other.homeCity == _this.homeCity)&&(identical(other.isHomeCityLoaded, _this.isHomeCityLoaded) || other.isHomeCityLoaded == _this.isHomeCityLoaded)&&(identical(other.isClearingCache, _this.isClearingCache) || other.isClearingCache == _this.isClearingCache)&&(identical(other.notice, _this.notice) || other.notice == _this.notice));
}


@override
int get hashCode {
  final _this = this as SettingsState;
  return Object.hash(runtimeType,_this.homeCity,_this.isHomeCityLoaded,_this.isClearingCache,_this.notice);
}

@override
String toString() {
  final _this = this as SettingsState;
  return 'SettingsState(homeCity: ${_this.homeCity}, isHomeCityLoaded: ${_this.isHomeCityLoaded}, isClearingCache: ${_this.isClearingCache}, notice: ${_this.notice})';
}


}

/// @nodoc
abstract mixin class $SettingsStateCopyWith<$Res>  {
  factory $SettingsStateCopyWith(SettingsState value, $Res Function(SettingsState) _then) = _$SettingsStateCopyWithImpl;
@useResult
$Res call({
 City? homeCity, bool isHomeCityLoaded, bool isClearingCache, SettingsNotice? notice
});


$CityCopyWith<$Res>? get homeCity;$SettingsNoticeCopyWith<$Res>? get notice;

}
/// @nodoc
class _$SettingsStateCopyWithImpl<$Res>
    implements $SettingsStateCopyWith<$Res> {
  _$SettingsStateCopyWithImpl(this._self, this._then);

  final SettingsState _self;
  final $Res Function(SettingsState) _then;

/// Create a copy of SettingsState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? homeCity = freezed,Object? isHomeCityLoaded = null,Object? isClearingCache = null,Object? notice = freezed,}) {
  return _then(SettingsState(
homeCity: freezed == homeCity ? _self.homeCity : homeCity // ignore: cast_nullable_to_non_nullable
as City?,isHomeCityLoaded: null == isHomeCityLoaded ? _self.isHomeCityLoaded : isHomeCityLoaded // ignore: cast_nullable_to_non_nullable
as bool,isClearingCache: null == isClearingCache ? _self.isClearingCache : isClearingCache // ignore: cast_nullable_to_non_nullable
as bool,notice: freezed == notice ? _self.notice : notice // ignore: cast_nullable_to_non_nullable
as SettingsNotice?,
  ));
}
/// Create a copy of SettingsState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$CityCopyWith<$Res>? get homeCity {
    if (_self.homeCity == null) {
    return null;
  }

  return $CityCopyWith<$Res>(_self.homeCity!, (value) {
    return _then(_self.copyWith(homeCity: value));
  });
}/// Create a copy of SettingsState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$SettingsNoticeCopyWith<$Res>? get notice {
    if (_self.notice == null) {
    return null;
  }

  return $SettingsNoticeCopyWith<$Res>(_self.notice!, (value) {
    return _then(_self.copyWith(notice: value));
  });
}
}



/// @nodoc


class _SettingsState implements SettingsState {
  const _SettingsState({this.homeCity, this.isHomeCityLoaded = false, this.isClearingCache = false, this.notice});
  

/// The saved home city, or null when none is saved or it can't be read.
@override final  City? homeCity;
/// False until the first read, so the tile doesn't flash "Not set".
@override@JsonKey() final  bool isHomeCityLoaded;
/// Whether Clear cache is running; a second request is ignored.
@override@JsonKey() final  bool isClearingCache;
/// Feedback to show once, or null. Cleared on the next emission.
@override final  SettingsNotice? notice;

/// Create a copy of SettingsState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$SettingsStateCopyWith<_SettingsState> get copyWith => __$SettingsStateCopyWithImpl<_SettingsState>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _SettingsState&&(identical(other.homeCity, homeCity) || other.homeCity == homeCity)&&(identical(other.isHomeCityLoaded, isHomeCityLoaded) || other.isHomeCityLoaded == isHomeCityLoaded)&&(identical(other.isClearingCache, isClearingCache) || other.isClearingCache == isClearingCache)&&(identical(other.notice, notice) || other.notice == notice));
}


@override
int get hashCode {
    return Object.hash(runtimeType,homeCity,isHomeCityLoaded,isClearingCache,notice);
}

@override
String toString() {
    return 'SettingsState(homeCity: $homeCity, isHomeCityLoaded: $isHomeCityLoaded, isClearingCache: $isClearingCache, notice: $notice)';
}


}

/// @nodoc
abstract mixin class _$SettingsStateCopyWith<$Res> implements $SettingsStateCopyWith<$Res> {
  factory _$SettingsStateCopyWith(_SettingsState value, $Res Function(_SettingsState) _then) = __$SettingsStateCopyWithImpl;
@override @useResult
$Res call({
 City? homeCity, bool isHomeCityLoaded, bool isClearingCache, SettingsNotice? notice
});


@override $CityCopyWith<$Res>? get homeCity;@override $SettingsNoticeCopyWith<$Res>? get notice;

}
/// @nodoc
class __$SettingsStateCopyWithImpl<$Res>
    implements _$SettingsStateCopyWith<$Res> {
  __$SettingsStateCopyWithImpl(this._self, this._then);

  final _SettingsState _self;
  final $Res Function(_SettingsState) _then;

/// Create a copy of SettingsState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? homeCity = freezed,Object? isHomeCityLoaded = null,Object? isClearingCache = null,Object? notice = freezed,}) {
  return _then(_SettingsState(
homeCity: freezed == homeCity ? _self.homeCity : homeCity // ignore: cast_nullable_to_non_nullable
as City?,isHomeCityLoaded: null == isHomeCityLoaded ? _self.isHomeCityLoaded : isHomeCityLoaded // ignore: cast_nullable_to_non_nullable
as bool,isClearingCache: null == isClearingCache ? _self.isClearingCache : isClearingCache // ignore: cast_nullable_to_non_nullable
as bool,notice: freezed == notice ? _self.notice : notice // ignore: cast_nullable_to_non_nullable
as SettingsNotice?,
  ));
}

/// Create a copy of SettingsState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$CityCopyWith<$Res>? get homeCity {
    if (_self.homeCity == null) {
    return null;
  }

  return $CityCopyWith<$Res>(_self.homeCity!, (value) {
    return _then(_self.copyWith(homeCity: value));
  });
}/// Create a copy of SettingsState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$SettingsNoticeCopyWith<$Res>? get notice {
    if (_self.notice == null) {
    return null;
  }

  return $SettingsNoticeCopyWith<$Res>(_self.notice!, (value) {
    return _then(_self.copyWith(notice: value));
  });
}
}

// dart format on
