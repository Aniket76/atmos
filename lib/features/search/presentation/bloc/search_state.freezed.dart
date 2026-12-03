// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'search_state.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$SearchState {





@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is SearchState);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'SearchState()';
}


}

/// @nodoc
class $SearchStateCopyWith<$Res>  {
$SearchStateCopyWith(SearchState _, $Res Function(SearchState) __);
}



/// @nodoc


class SearchInitial implements SearchState {
  const SearchInitial();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is SearchInitial);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'SearchState.initial()';
}


}




/// @nodoc


class SearchIdle implements SearchState {
  const SearchIdle({required  List<RecentSearch> recents, this.notice}): _recents = recents;
  

/// The recent searches, newest first.
 final  List<RecentSearch> _recents;
/// The recent searches, newest first.
 List<RecentSearch> get recents {
  if (_recents is EqualUnmodifiableListView) return _recents;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_recents);
}

/// Feedback to show once, then dropped by the next emission.
 final  SearchNotice? notice;

/// Create a copy of SearchState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$SearchIdleCopyWith<SearchIdle> get copyWith => _$SearchIdleCopyWithImpl<SearchIdle>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is SearchIdle&&const DeepCollectionEquality().equals(other.recents, _recents)&&(identical(other.notice, notice) || other.notice == notice));
}


@override
int get hashCode {
    return Object.hash(runtimeType,const DeepCollectionEquality().hash(_recents),notice);
}

@override
String toString() {
    return 'SearchState.idle(recents: $recents, notice: $notice)';
}


}

/// @nodoc
abstract mixin class $SearchIdleCopyWith<$Res> implements $SearchStateCopyWith<$Res> {
  factory $SearchIdleCopyWith(SearchIdle value, $Res Function(SearchIdle) _then) = _$SearchIdleCopyWithImpl;
@useResult
$Res call({
 List<RecentSearch> recents, SearchNotice? notice
});




}
/// @nodoc
class _$SearchIdleCopyWithImpl<$Res>
    implements $SearchIdleCopyWith<$Res> {
  _$SearchIdleCopyWithImpl(this._self, this._then);

  final SearchIdle _self;
  final $Res Function(SearchIdle) _then;

/// Create a copy of SearchState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? recents = null,Object? notice = freezed,}) {
  return _then(SearchIdle(
recents: null == recents ? _self._recents : recents // ignore: cast_nullable_to_non_nullable
as List<RecentSearch>,notice: freezed == notice ? _self.notice : notice // ignore: cast_nullable_to_non_nullable
as SearchNotice?,
  ));
}


}

/// @nodoc


class SearchLoading implements SearchState {
  const SearchLoading({required this.query});
  

/// The trimmed query.
 final  String query;

/// Create a copy of SearchState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$SearchLoadingCopyWith<SearchLoading> get copyWith => _$SearchLoadingCopyWithImpl<SearchLoading>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is SearchLoading&&(identical(other.query, query) || other.query == query));
}


@override
int get hashCode {
    return Object.hash(runtimeType,query);
}

@override
String toString() {
    return 'SearchState.loading(query: $query)';
}


}

/// @nodoc
abstract mixin class $SearchLoadingCopyWith<$Res> implements $SearchStateCopyWith<$Res> {
  factory $SearchLoadingCopyWith(SearchLoading value, $Res Function(SearchLoading) _then) = _$SearchLoadingCopyWithImpl;
@useResult
$Res call({
 String query
});




}
/// @nodoc
class _$SearchLoadingCopyWithImpl<$Res>
    implements $SearchLoadingCopyWith<$Res> {
  _$SearchLoadingCopyWithImpl(this._self, this._then);

  final SearchLoading _self;
  final $Res Function(SearchLoading) _then;

/// Create a copy of SearchState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? query = null,}) {
  return _then(SearchLoading(
query: null == query ? _self.query : query // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

/// @nodoc


class SearchResults implements SearchState {
  const SearchResults({required this.query, required  List<City> cities}): _cities = cities;
  

/// The trimmed query, used to bold the matching prefix.
 final  String query;
/// The matches.
 final  List<City> _cities;
/// The matches.
 List<City> get cities {
  if (_cities is EqualUnmodifiableListView) return _cities;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_cities);
}


/// Create a copy of SearchState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$SearchResultsCopyWith<SearchResults> get copyWith => _$SearchResultsCopyWithImpl<SearchResults>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is SearchResults&&(identical(other.query, query) || other.query == query)&&const DeepCollectionEquality().equals(other.cities, _cities));
}


@override
int get hashCode {
    return Object.hash(runtimeType,query,const DeepCollectionEquality().hash(_cities));
}

@override
String toString() {
    return 'SearchState.results(query: $query, cities: $cities)';
}


}

/// @nodoc
abstract mixin class $SearchResultsCopyWith<$Res> implements $SearchStateCopyWith<$Res> {
  factory $SearchResultsCopyWith(SearchResults value, $Res Function(SearchResults) _then) = _$SearchResultsCopyWithImpl;
@useResult
$Res call({
 String query, List<City> cities
});




}
/// @nodoc
class _$SearchResultsCopyWithImpl<$Res>
    implements $SearchResultsCopyWith<$Res> {
  _$SearchResultsCopyWithImpl(this._self, this._then);

  final SearchResults _self;
  final $Res Function(SearchResults) _then;

/// Create a copy of SearchState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? query = null,Object? cities = null,}) {
  return _then(SearchResults(
query: null == query ? _self.query : query // ignore: cast_nullable_to_non_nullable
as String,cities: null == cities ? _self._cities : cities // ignore: cast_nullable_to_non_nullable
as List<City>,
  ));
}


}

/// @nodoc


class SearchNoResults implements SearchState {
  const SearchNoResults({required this.query});
  

/// The trimmed query.
 final  String query;

/// Create a copy of SearchState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$SearchNoResultsCopyWith<SearchNoResults> get copyWith => _$SearchNoResultsCopyWithImpl<SearchNoResults>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is SearchNoResults&&(identical(other.query, query) || other.query == query));
}


@override
int get hashCode {
    return Object.hash(runtimeType,query);
}

@override
String toString() {
    return 'SearchState.noResults(query: $query)';
}


}

/// @nodoc
abstract mixin class $SearchNoResultsCopyWith<$Res> implements $SearchStateCopyWith<$Res> {
  factory $SearchNoResultsCopyWith(SearchNoResults value, $Res Function(SearchNoResults) _then) = _$SearchNoResultsCopyWithImpl;
@useResult
$Res call({
 String query
});




}
/// @nodoc
class _$SearchNoResultsCopyWithImpl<$Res>
    implements $SearchNoResultsCopyWith<$Res> {
  _$SearchNoResultsCopyWithImpl(this._self, this._then);

  final SearchNoResults _self;
  final $Res Function(SearchNoResults) _then;

/// Create a copy of SearchState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? query = null,}) {
  return _then(SearchNoResults(
query: null == query ? _self.query : query // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

/// @nodoc


class SearchOffline implements SearchState {
  const SearchOffline({required this.query, required  List<RecentSearch> recents}): _recents = recents;
  

/// The trimmed query.
 final  String query;
/// Recent searches, which still open from the cache.
 final  List<RecentSearch> _recents;
/// Recent searches, which still open from the cache.
 List<RecentSearch> get recents {
  if (_recents is EqualUnmodifiableListView) return _recents;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_recents);
}


/// Create a copy of SearchState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$SearchOfflineCopyWith<SearchOffline> get copyWith => _$SearchOfflineCopyWithImpl<SearchOffline>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is SearchOffline&&(identical(other.query, query) || other.query == query)&&const DeepCollectionEquality().equals(other.recents, _recents));
}


@override
int get hashCode {
    return Object.hash(runtimeType,query,const DeepCollectionEquality().hash(_recents));
}

@override
String toString() {
    return 'SearchState.offline(query: $query, recents: $recents)';
}


}

/// @nodoc
abstract mixin class $SearchOfflineCopyWith<$Res> implements $SearchStateCopyWith<$Res> {
  factory $SearchOfflineCopyWith(SearchOffline value, $Res Function(SearchOffline) _then) = _$SearchOfflineCopyWithImpl;
@useResult
$Res call({
 String query, List<RecentSearch> recents
});




}
/// @nodoc
class _$SearchOfflineCopyWithImpl<$Res>
    implements $SearchOfflineCopyWith<$Res> {
  _$SearchOfflineCopyWithImpl(this._self, this._then);

  final SearchOffline _self;
  final $Res Function(SearchOffline) _then;

/// Create a copy of SearchState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? query = null,Object? recents = null,}) {
  return _then(SearchOffline(
query: null == query ? _self.query : query // ignore: cast_nullable_to_non_nullable
as String,recents: null == recents ? _self._recents : recents // ignore: cast_nullable_to_non_nullable
as List<RecentSearch>,
  ));
}


}

/// @nodoc


class SearchFailure implements SearchState {
  const SearchFailure({required this.query, required this.failure});
  

/// The trimmed query, so Retry can search again.
 final  String query;
/// Why it failed.
 final  Failure failure;

/// Create a copy of SearchState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$SearchFailureCopyWith<SearchFailure> get copyWith => _$SearchFailureCopyWithImpl<SearchFailure>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is SearchFailure&&(identical(other.query, query) || other.query == query)&&(identical(other.failure, failure) || other.failure == failure));
}


@override
int get hashCode {
    return Object.hash(runtimeType,query,failure);
}

@override
String toString() {
    return 'SearchState.failure(query: $query, failure: $failure)';
}


}

/// @nodoc
abstract mixin class $SearchFailureCopyWith<$Res> implements $SearchStateCopyWith<$Res> {
  factory $SearchFailureCopyWith(SearchFailure value, $Res Function(SearchFailure) _then) = _$SearchFailureCopyWithImpl;
@useResult
$Res call({
 String query, Failure failure
});


$FailureCopyWith<$Res> get failure;

}
/// @nodoc
class _$SearchFailureCopyWithImpl<$Res>
    implements $SearchFailureCopyWith<$Res> {
  _$SearchFailureCopyWithImpl(this._self, this._then);

  final SearchFailure _self;
  final $Res Function(SearchFailure) _then;

/// Create a copy of SearchState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? query = null,Object? failure = null,}) {
  return _then(SearchFailure(
query: null == query ? _self.query : query // ignore: cast_nullable_to_non_nullable
as String,failure: null == failure ? _self.failure : failure // ignore: cast_nullable_to_non_nullable
as Failure,
  ));
}

/// Create a copy of SearchState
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
