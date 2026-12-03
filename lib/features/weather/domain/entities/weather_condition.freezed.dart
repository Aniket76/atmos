// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'weather_condition.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$WeatherCondition {

/// The OpenWeather condition code, for example `802`.
 int get code;/// The family of [code].
 ConditionGroup get group;/// Whether it is daytime. From the icon suffix (current weather) or
/// `sys.pod` (forecast), so night icons and the clear-night tint work.
 bool get isDay;
/// Create a copy of WeatherCondition
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$WeatherConditionCopyWith<WeatherCondition> get copyWith => _$WeatherConditionCopyWithImpl<WeatherCondition>(this as WeatherCondition, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as WeatherCondition;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is WeatherCondition&&(identical(other.code, _this.code) || other.code == _this.code)&&(identical(other.group, _this.group) || other.group == _this.group)&&(identical(other.isDay, _this.isDay) || other.isDay == _this.isDay));
}


@override
int get hashCode {
  final _this = this as WeatherCondition;
  return Object.hash(runtimeType,_this.code,_this.group,_this.isDay);
}

@override
String toString() {
  final _this = this as WeatherCondition;
  return 'WeatherCondition(code: ${_this.code}, group: ${_this.group}, isDay: ${_this.isDay})';
}


}

/// @nodoc
abstract mixin class $WeatherConditionCopyWith<$Res>  {
  factory $WeatherConditionCopyWith(WeatherCondition value, $Res Function(WeatherCondition) _then) = _$WeatherConditionCopyWithImpl;
@useResult
$Res call({
 int code, ConditionGroup group, bool isDay
});




}
/// @nodoc
class _$WeatherConditionCopyWithImpl<$Res>
    implements $WeatherConditionCopyWith<$Res> {
  _$WeatherConditionCopyWithImpl(this._self, this._then);

  final WeatherCondition _self;
  final $Res Function(WeatherCondition) _then;

/// Create a copy of WeatherCondition
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? code = null,Object? group = null,Object? isDay = null,}) {
  return _then(WeatherCondition(
code: null == code ? _self.code : code // ignore: cast_nullable_to_non_nullable
as int,group: null == group ? _self.group : group // ignore: cast_nullable_to_non_nullable
as ConditionGroup,isDay: null == isDay ? _self.isDay : isDay // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

}



/// @nodoc


class _WeatherCondition implements WeatherCondition {
  const _WeatherCondition({required this.code, required this.group, required this.isDay});
  

/// The OpenWeather condition code, for example `802`.
@override final  int code;
/// The family of [code].
@override final  ConditionGroup group;
/// Whether it is daytime. From the icon suffix (current weather) or
/// `sys.pod` (forecast), so night icons and the clear-night tint work.
@override final  bool isDay;

/// Create a copy of WeatherCondition
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$WeatherConditionCopyWith<_WeatherCondition> get copyWith => __$WeatherConditionCopyWithImpl<_WeatherCondition>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _WeatherCondition&&(identical(other.code, code) || other.code == code)&&(identical(other.group, group) || other.group == group)&&(identical(other.isDay, isDay) || other.isDay == isDay));
}


@override
int get hashCode {
    return Object.hash(runtimeType,code,group,isDay);
}

@override
String toString() {
    return 'WeatherCondition(code: $code, group: $group, isDay: $isDay)';
}


}

/// @nodoc
abstract mixin class _$WeatherConditionCopyWith<$Res> implements $WeatherConditionCopyWith<$Res> {
  factory _$WeatherConditionCopyWith(_WeatherCondition value, $Res Function(_WeatherCondition) _then) = __$WeatherConditionCopyWithImpl;
@override @useResult
$Res call({
 int code, ConditionGroup group, bool isDay
});




}
/// @nodoc
class __$WeatherConditionCopyWithImpl<$Res>
    implements _$WeatherConditionCopyWith<$Res> {
  __$WeatherConditionCopyWithImpl(this._self, this._then);

  final _WeatherCondition _self;
  final $Res Function(_WeatherCondition) _then;

/// Create a copy of WeatherCondition
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? code = null,Object? group = null,Object? isDay = null,}) {
  return _then(_WeatherCondition(
code: null == code ? _self.code : code // ignore: cast_nullable_to_non_nullable
as int,group: null == group ? _self.group : group // ignore: cast_nullable_to_non_nullable
as ConditionGroup,isDay: null == isDay ? _self.isDay : isDay // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}

// dart format on
