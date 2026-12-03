// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'favorite_toggle_state.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$FavoriteToggleNotice {





@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is FavoriteToggleNotice);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'FavoriteToggleNotice()';
}


}

/// @nodoc
class $FavoriteToggleNoticeCopyWith<$Res>  {
$FavoriteToggleNoticeCopyWith(FavoriteToggleNotice _, $Res Function(FavoriteToggleNotice) __);
}



/// @nodoc


class FavoriteLimitReachedNotice implements FavoriteToggleNotice {
  const FavoriteLimitReachedNotice();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is FavoriteLimitReachedNotice);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'FavoriteToggleNotice.limitReached()';
}


}




/// @nodoc


class FavoriteFailedNotice implements FavoriteToggleNotice {
  const FavoriteFailedNotice(this.failure);
  

 final  Failure failure;

/// Create a copy of FavoriteToggleNotice
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$FavoriteFailedNoticeCopyWith<FavoriteFailedNotice> get copyWith => _$FavoriteFailedNoticeCopyWithImpl<FavoriteFailedNotice>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is FavoriteFailedNotice&&(identical(other.failure, failure) || other.failure == failure));
}


@override
int get hashCode {
    return Object.hash(runtimeType,failure);
}

@override
String toString() {
    return 'FavoriteToggleNotice.failed(failure: $failure)';
}


}

/// @nodoc
abstract mixin class $FavoriteFailedNoticeCopyWith<$Res> implements $FavoriteToggleNoticeCopyWith<$Res> {
  factory $FavoriteFailedNoticeCopyWith(FavoriteFailedNotice value, $Res Function(FavoriteFailedNotice) _then) = _$FavoriteFailedNoticeCopyWithImpl;
@useResult
$Res call({
 Failure failure
});


$FailureCopyWith<$Res> get failure;

}
/// @nodoc
class _$FavoriteFailedNoticeCopyWithImpl<$Res>
    implements $FavoriteFailedNoticeCopyWith<$Res> {
  _$FavoriteFailedNoticeCopyWithImpl(this._self, this._then);

  final FavoriteFailedNotice _self;
  final $Res Function(FavoriteFailedNotice) _then;

/// Create a copy of FavoriteToggleNotice
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? failure = null,}) {
  return _then(FavoriteFailedNotice(
null == failure ? _self.failure : failure // ignore: cast_nullable_to_non_nullable
as Failure,
  ));
}

/// Create a copy of FavoriteToggleNotice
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
mixin _$FavoriteToggleState {





@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is FavoriteToggleState);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'FavoriteToggleState()';
}


}

/// @nodoc
class $FavoriteToggleStateCopyWith<$Res>  {
$FavoriteToggleStateCopyWith(FavoriteToggleState _, $Res Function(FavoriteToggleState) __);
}



/// @nodoc


class FavoriteToggleLoading implements FavoriteToggleState {
  const FavoriteToggleLoading();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is FavoriteToggleLoading);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'FavoriteToggleState.loading()';
}


}




/// @nodoc


class FavoriteToggleReady implements FavoriteToggleState {
  const FavoriteToggleReady({required this.isFavorite, required this.isAtLimit, this.isUpdating = false, this.notice});
  

/// Whether the city is saved. Follows the database, never a tap.
 final  bool isFavorite;
/// Whether the maximum number of favourites is saved.
 final  bool isAtLimit;
/// Whether an add or remove is running. Taps are ignored meanwhile.
@JsonKey() final  bool isUpdating;
/// Feedback to show once, or null.
 final  FavoriteToggleNotice? notice;

/// Create a copy of FavoriteToggleState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$FavoriteToggleReadyCopyWith<FavoriteToggleReady> get copyWith => _$FavoriteToggleReadyCopyWithImpl<FavoriteToggleReady>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is FavoriteToggleReady&&(identical(other.isFavorite, isFavorite) || other.isFavorite == isFavorite)&&(identical(other.isAtLimit, isAtLimit) || other.isAtLimit == isAtLimit)&&(identical(other.isUpdating, isUpdating) || other.isUpdating == isUpdating)&&(identical(other.notice, notice) || other.notice == notice));
}


@override
int get hashCode {
    return Object.hash(runtimeType,isFavorite,isAtLimit,isUpdating,notice);
}

@override
String toString() {
    return 'FavoriteToggleState.ready(isFavorite: $isFavorite, isAtLimit: $isAtLimit, isUpdating: $isUpdating, notice: $notice)';
}


}

/// @nodoc
abstract mixin class $FavoriteToggleReadyCopyWith<$Res> implements $FavoriteToggleStateCopyWith<$Res> {
  factory $FavoriteToggleReadyCopyWith(FavoriteToggleReady value, $Res Function(FavoriteToggleReady) _then) = _$FavoriteToggleReadyCopyWithImpl;
@useResult
$Res call({
 bool isFavorite, bool isAtLimit, bool isUpdating, FavoriteToggleNotice? notice
});


$FavoriteToggleNoticeCopyWith<$Res>? get notice;

}
/// @nodoc
class _$FavoriteToggleReadyCopyWithImpl<$Res>
    implements $FavoriteToggleReadyCopyWith<$Res> {
  _$FavoriteToggleReadyCopyWithImpl(this._self, this._then);

  final FavoriteToggleReady _self;
  final $Res Function(FavoriteToggleReady) _then;

/// Create a copy of FavoriteToggleState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? isFavorite = null,Object? isAtLimit = null,Object? isUpdating = null,Object? notice = freezed,}) {
  return _then(FavoriteToggleReady(
isFavorite: null == isFavorite ? _self.isFavorite : isFavorite // ignore: cast_nullable_to_non_nullable
as bool,isAtLimit: null == isAtLimit ? _self.isAtLimit : isAtLimit // ignore: cast_nullable_to_non_nullable
as bool,isUpdating: null == isUpdating ? _self.isUpdating : isUpdating // ignore: cast_nullable_to_non_nullable
as bool,notice: freezed == notice ? _self.notice : notice // ignore: cast_nullable_to_non_nullable
as FavoriteToggleNotice?,
  ));
}

/// Create a copy of FavoriteToggleState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$FavoriteToggleNoticeCopyWith<$Res>? get notice {
    if (_self.notice == null) {
    return null;
  }

  return $FavoriteToggleNoticeCopyWith<$Res>(_self.notice!, (value) {
    return _then(_self.copyWith(notice: value));
  });
}
}

// dart format on
