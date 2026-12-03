// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'condition_dto.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$ConditionDto {

 int get id; String get icon;
/// Create a copy of ConditionDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ConditionDtoCopyWith<ConditionDto> get copyWith => _$ConditionDtoCopyWithImpl<ConditionDto>(this as ConditionDto, _$identity);

  /// Serializes this ConditionDto to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as ConditionDto;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ConditionDto&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.icon, _this.icon) || other.icon == _this.icon));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as ConditionDto;
  return Object.hash(runtimeType,_this.id,_this.icon);
}

@override
String toString() {
  final _this = this as ConditionDto;
  return 'ConditionDto(id: ${_this.id}, icon: ${_this.icon})';
}


}

/// @nodoc
abstract mixin class $ConditionDtoCopyWith<$Res>  {
  factory $ConditionDtoCopyWith(ConditionDto value, $Res Function(ConditionDto) _then) = _$ConditionDtoCopyWithImpl;
@useResult
$Res call({
 int id, String icon
});




}
/// @nodoc
class _$ConditionDtoCopyWithImpl<$Res>
    implements $ConditionDtoCopyWith<$Res> {
  _$ConditionDtoCopyWithImpl(this._self, this._then);

  final ConditionDto _self;
  final $Res Function(ConditionDto) _then;

/// Create a copy of ConditionDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? icon = null,}) {
  return _then(ConditionDto(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int,icon: null == icon ? _self.icon : icon // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}



/// @nodoc
@JsonSerializable()

class _ConditionDto implements ConditionDto {
  const _ConditionDto({required this.id, required this.icon});
  factory _ConditionDto.fromJson(Map<String, dynamic> json) => _$ConditionDtoFromJson(json);

@override final  int id;
@override final  String icon;

/// Create a copy of ConditionDto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ConditionDtoCopyWith<_ConditionDto> get copyWith => __$ConditionDtoCopyWithImpl<_ConditionDto>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$ConditionDtoToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ConditionDto&&(identical(other.id, id) || other.id == id)&&(identical(other.icon, icon) || other.icon == icon));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,icon);
}

@override
String toString() {
    return 'ConditionDto(id: $id, icon: $icon)';
}


}

/// @nodoc
abstract mixin class _$ConditionDtoCopyWith<$Res> implements $ConditionDtoCopyWith<$Res> {
  factory _$ConditionDtoCopyWith(_ConditionDto value, $Res Function(_ConditionDto) _then) = __$ConditionDtoCopyWithImpl;
@override @useResult
$Res call({
 int id, String icon
});




}
/// @nodoc
class __$ConditionDtoCopyWithImpl<$Res>
    implements _$ConditionDtoCopyWith<$Res> {
  __$ConditionDtoCopyWithImpl(this._self, this._then);

  final _ConditionDto _self;
  final $Res Function(_ConditionDto) _then;

/// Create a copy of ConditionDto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? icon = null,}) {
  return _then(_ConditionDto(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int,icon: null == icon ? _self.icon : icon // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

// dart format on
