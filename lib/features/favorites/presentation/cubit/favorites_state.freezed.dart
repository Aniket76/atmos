// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'favorites_state.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$FavoritesNotice {





@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is FavoritesNotice);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'FavoritesNotice()';
}


}

/// @nodoc
class $FavoritesNoticeCopyWith<$Res>  {
$FavoritesNoticeCopyWith(FavoritesNotice _, $Res Function(FavoritesNotice) __);
}



/// @nodoc


class FavoriteRemovedNotice implements FavoritesNotice {
  const FavoriteRemovedNotice(this.favorite);
  

 final  FavoriteCity favorite;

/// Create a copy of FavoritesNotice
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$FavoriteRemovedNoticeCopyWith<FavoriteRemovedNotice> get copyWith => _$FavoriteRemovedNoticeCopyWithImpl<FavoriteRemovedNotice>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is FavoriteRemovedNotice&&(identical(other.favorite, favorite) || other.favorite == favorite));
}


@override
int get hashCode {
    return Object.hash(runtimeType,favorite);
}

@override
String toString() {
    return 'FavoritesNotice.removed(favorite: $favorite)';
}


}

/// @nodoc
abstract mixin class $FavoriteRemovedNoticeCopyWith<$Res> implements $FavoritesNoticeCopyWith<$Res> {
  factory $FavoriteRemovedNoticeCopyWith(FavoriteRemovedNotice value, $Res Function(FavoriteRemovedNotice) _then) = _$FavoriteRemovedNoticeCopyWithImpl;
@useResult
$Res call({
 FavoriteCity favorite
});


$FavoriteCityCopyWith<$Res> get favorite;

}
/// @nodoc
class _$FavoriteRemovedNoticeCopyWithImpl<$Res>
    implements $FavoriteRemovedNoticeCopyWith<$Res> {
  _$FavoriteRemovedNoticeCopyWithImpl(this._self, this._then);

  final FavoriteRemovedNotice _self;
  final $Res Function(FavoriteRemovedNotice) _then;

/// Create a copy of FavoritesNotice
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? favorite = null,}) {
  return _then(FavoriteRemovedNotice(
null == favorite ? _self.favorite : favorite // ignore: cast_nullable_to_non_nullable
as FavoriteCity,
  ));
}

/// Create a copy of FavoritesNotice
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$FavoriteCityCopyWith<$Res> get favorite {
  
  return $FavoriteCityCopyWith<$Res>(_self.favorite, (value) {
    return _then(_self.copyWith(favorite: value));
  });
}
}

/// @nodoc


class FavoritesOfflineNotice implements FavoritesNotice {
  const FavoritesOfflineNotice();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is FavoritesOfflineNotice);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'FavoritesNotice.offline()';
}


}




/// @nodoc


class FavoritesLimitReachedNotice implements FavoritesNotice {
  const FavoritesLimitReachedNotice();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is FavoritesLimitReachedNotice);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'FavoritesNotice.limitReached()';
}


}




/// @nodoc


class FavoritesFailedNotice implements FavoritesNotice {
  const FavoritesFailedNotice(this.failure);
  

 final  Failure failure;

/// Create a copy of FavoritesNotice
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$FavoritesFailedNoticeCopyWith<FavoritesFailedNotice> get copyWith => _$FavoritesFailedNoticeCopyWithImpl<FavoritesFailedNotice>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is FavoritesFailedNotice&&(identical(other.failure, failure) || other.failure == failure));
}


@override
int get hashCode {
    return Object.hash(runtimeType,failure);
}

@override
String toString() {
    return 'FavoritesNotice.failed(failure: $failure)';
}


}

/// @nodoc
abstract mixin class $FavoritesFailedNoticeCopyWith<$Res> implements $FavoritesNoticeCopyWith<$Res> {
  factory $FavoritesFailedNoticeCopyWith(FavoritesFailedNotice value, $Res Function(FavoritesFailedNotice) _then) = _$FavoritesFailedNoticeCopyWithImpl;
@useResult
$Res call({
 Failure failure
});


$FailureCopyWith<$Res> get failure;

}
/// @nodoc
class _$FavoritesFailedNoticeCopyWithImpl<$Res>
    implements $FavoritesFailedNoticeCopyWith<$Res> {
  _$FavoritesFailedNoticeCopyWithImpl(this._self, this._then);

  final FavoritesFailedNotice _self;
  final $Res Function(FavoritesFailedNotice) _then;

/// Create a copy of FavoritesNotice
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? failure = null,}) {
  return _then(FavoritesFailedNotice(
null == failure ? _self.failure : failure // ignore: cast_nullable_to_non_nullable
as Failure,
  ));
}

/// Create a copy of FavoritesNotice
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
mixin _$FavoritesState {





@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is FavoritesState);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'FavoritesState()';
}


}

/// @nodoc
class $FavoritesStateCopyWith<$Res>  {
$FavoritesStateCopyWith(FavoritesState _, $Res Function(FavoritesState) __);
}



/// @nodoc


class FavoritesLoading implements FavoritesState {
  const FavoritesLoading();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is FavoritesLoading);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'FavoritesState.loading()';
}


}




/// @nodoc


class FavoritesLoaded implements FavoritesState {
  const FavoritesLoaded({required  List<FavoriteItem> items, required this.now, this.isRefreshing = false, this.notice}): _items = items;
  

/// The saved cities in the user's order.
 final  List<FavoriteItem> _items;
/// The saved cities in the user's order.
 List<FavoriteItem> get items {
  if (_items is EqualUnmodifiableListView) return _items;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_items);
}

/// The time the list was built, so tiles judge age the same way.
 final  DateTime now;
/// Whether a pull to refresh is running.
@JsonKey() final  bool isRefreshing;
/// Feedback to show once, or null.
 final  FavoritesNotice? notice;

/// Create a copy of FavoritesState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$FavoritesLoadedCopyWith<FavoritesLoaded> get copyWith => _$FavoritesLoadedCopyWithImpl<FavoritesLoaded>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is FavoritesLoaded&&const DeepCollectionEquality().equals(other.items, _items)&&(identical(other.now, now) || other.now == now)&&(identical(other.isRefreshing, isRefreshing) || other.isRefreshing == isRefreshing)&&(identical(other.notice, notice) || other.notice == notice));
}


@override
int get hashCode {
    return Object.hash(runtimeType,const DeepCollectionEquality().hash(_items),now,isRefreshing,notice);
}

@override
String toString() {
    return 'FavoritesState.loaded(items: $items, now: $now, isRefreshing: $isRefreshing, notice: $notice)';
}


}

/// @nodoc
abstract mixin class $FavoritesLoadedCopyWith<$Res> implements $FavoritesStateCopyWith<$Res> {
  factory $FavoritesLoadedCopyWith(FavoritesLoaded value, $Res Function(FavoritesLoaded) _then) = _$FavoritesLoadedCopyWithImpl;
@useResult
$Res call({
 List<FavoriteItem> items, DateTime now, bool isRefreshing, FavoritesNotice? notice
});


$FavoritesNoticeCopyWith<$Res>? get notice;

}
/// @nodoc
class _$FavoritesLoadedCopyWithImpl<$Res>
    implements $FavoritesLoadedCopyWith<$Res> {
  _$FavoritesLoadedCopyWithImpl(this._self, this._then);

  final FavoritesLoaded _self;
  final $Res Function(FavoritesLoaded) _then;

/// Create a copy of FavoritesState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? items = null,Object? now = null,Object? isRefreshing = null,Object? notice = freezed,}) {
  return _then(FavoritesLoaded(
items: null == items ? _self._items : items // ignore: cast_nullable_to_non_nullable
as List<FavoriteItem>,now: null == now ? _self.now : now // ignore: cast_nullable_to_non_nullable
as DateTime,isRefreshing: null == isRefreshing ? _self.isRefreshing : isRefreshing // ignore: cast_nullable_to_non_nullable
as bool,notice: freezed == notice ? _self.notice : notice // ignore: cast_nullable_to_non_nullable
as FavoritesNotice?,
  ));
}

/// Create a copy of FavoritesState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$FavoritesNoticeCopyWith<$Res>? get notice {
    if (_self.notice == null) {
    return null;
  }

  return $FavoritesNoticeCopyWith<$Res>(_self.notice!, (value) {
    return _then(_self.copyWith(notice: value));
  });
}
}

// dart format on
