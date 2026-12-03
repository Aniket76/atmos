// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'clouds_dto.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$CloudsDto {

 int get all;
/// Create a copy of CloudsDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$CloudsDtoCopyWith<CloudsDto> get copyWith => _$CloudsDtoCopyWithImpl<CloudsDto>(this as CloudsDto, _$identity);

  /// Serializes this CloudsDto to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as CloudsDto;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is CloudsDto&&(identical(other.all, _this.all) || other.all == _this.all));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as CloudsDto;
  return Object.hash(runtimeType,_this.all);
}

@override
String toString() {
  final _this = this as CloudsDto;
  return 'CloudsDto(all: ${_this.all})';
}


}

/// @nodoc
abstract mixin class $CloudsDtoCopyWith<$Res>  {
  factory $CloudsDtoCopyWith(CloudsDto value, $Res Function(CloudsDto) _then) = _$CloudsDtoCopyWithImpl;
@useResult
$Res call({
 int all
});




}
/// @nodoc
class _$CloudsDtoCopyWithImpl<$Res>
    implements $CloudsDtoCopyWith<$Res> {
  _$CloudsDtoCopyWithImpl(this._self, this._then);

  final CloudsDto _self;
  final $Res Function(CloudsDto) _then;

/// Create a copy of CloudsDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? all = null,}) {
  return _then(CloudsDto(
all: null == all ? _self.all : all // ignore: cast_nullable_to_non_nullable
as int,
  ));
}

}



/// @nodoc
@JsonSerializable()

class _CloudsDto implements CloudsDto {
  const _CloudsDto({required this.all});
  factory _CloudsDto.fromJson(Map<String, dynamic> json) => _$CloudsDtoFromJson(json);

@override final  int all;

/// Create a copy of CloudsDto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$CloudsDtoCopyWith<_CloudsDto> get copyWith => __$CloudsDtoCopyWithImpl<_CloudsDto>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$CloudsDtoToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _CloudsDto&&(identical(other.all, all) || other.all == all));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,all);
}

@override
String toString() {
    return 'CloudsDto(all: $all)';
}


}

/// @nodoc
abstract mixin class _$CloudsDtoCopyWith<$Res> implements $CloudsDtoCopyWith<$Res> {
  factory _$CloudsDtoCopyWith(_CloudsDto value, $Res Function(_CloudsDto) _then) = __$CloudsDtoCopyWithImpl;
@override @useResult
$Res call({
 int all
});




}
/// @nodoc
class __$CloudsDtoCopyWithImpl<$Res>
    implements _$CloudsDtoCopyWith<$Res> {
  __$CloudsDtoCopyWithImpl(this._self, this._then);

  final _CloudsDto _self;
  final $Res Function(_CloudsDto) _then;

/// Create a copy of CloudsDto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? all = null,}) {
  return _then(_CloudsDto(
all: null == all ? _self.all : all // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}

// dart format on
