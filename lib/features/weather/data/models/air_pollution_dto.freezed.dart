// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'air_pollution_dto.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$AirPollutionDto {

@JsonKey(name: 'list') List<AirPollutionItemDto> get items;
/// Create a copy of AirPollutionDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$AirPollutionDtoCopyWith<AirPollutionDto> get copyWith => _$AirPollutionDtoCopyWithImpl<AirPollutionDto>(this as AirPollutionDto, _$identity);

  /// Serializes this AirPollutionDto to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as AirPollutionDto;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is AirPollutionDto&&const DeepCollectionEquality().equals(other.items, _this.items));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as AirPollutionDto;
  return Object.hash(runtimeType,const DeepCollectionEquality().hash(_this.items));
}

@override
String toString() {
  final _this = this as AirPollutionDto;
  return 'AirPollutionDto(items: ${_this.items})';
}


}

/// @nodoc
abstract mixin class $AirPollutionDtoCopyWith<$Res>  {
  factory $AirPollutionDtoCopyWith(AirPollutionDto value, $Res Function(AirPollutionDto) _then) = _$AirPollutionDtoCopyWithImpl;
@useResult
$Res call({
@JsonKey(name: 'list') List<AirPollutionItemDto> items
});




}
/// @nodoc
class _$AirPollutionDtoCopyWithImpl<$Res>
    implements $AirPollutionDtoCopyWith<$Res> {
  _$AirPollutionDtoCopyWithImpl(this._self, this._then);

  final AirPollutionDto _self;
  final $Res Function(AirPollutionDto) _then;

/// Create a copy of AirPollutionDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? items = null,}) {
  return _then(AirPollutionDto(
items: null == items ? _self.items : items // ignore: cast_nullable_to_non_nullable
as List<AirPollutionItemDto>,
  ));
}

}



/// @nodoc
@JsonSerializable()

class _AirPollutionDto implements AirPollutionDto {
  const _AirPollutionDto({@JsonKey(name: 'list') required  List<AirPollutionItemDto> items}): _items = items;
  factory _AirPollutionDto.fromJson(Map<String, dynamic> json) => _$AirPollutionDtoFromJson(json);

 final  List<AirPollutionItemDto> _items;
@override@JsonKey(name: 'list') List<AirPollutionItemDto> get items {
  if (_items is EqualUnmodifiableListView) return _items;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_items);
}


/// Create a copy of AirPollutionDto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$AirPollutionDtoCopyWith<_AirPollutionDto> get copyWith => __$AirPollutionDtoCopyWithImpl<_AirPollutionDto>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$AirPollutionDtoToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _AirPollutionDto&&const DeepCollectionEquality().equals(other.items, _items));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,const DeepCollectionEquality().hash(_items));
}

@override
String toString() {
    return 'AirPollutionDto(items: $items)';
}


}

/// @nodoc
abstract mixin class _$AirPollutionDtoCopyWith<$Res> implements $AirPollutionDtoCopyWith<$Res> {
  factory _$AirPollutionDtoCopyWith(_AirPollutionDto value, $Res Function(_AirPollutionDto) _then) = __$AirPollutionDtoCopyWithImpl;
@override @useResult
$Res call({
@JsonKey(name: 'list') List<AirPollutionItemDto> items
});




}
/// @nodoc
class __$AirPollutionDtoCopyWithImpl<$Res>
    implements _$AirPollutionDtoCopyWith<$Res> {
  __$AirPollutionDtoCopyWithImpl(this._self, this._then);

  final _AirPollutionDto _self;
  final $Res Function(_AirPollutionDto) _then;

/// Create a copy of AirPollutionDto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? items = null,}) {
  return _then(_AirPollutionDto(
items: null == items ? _self._items : items // ignore: cast_nullable_to_non_nullable
as List<AirPollutionItemDto>,
  ));
}


}

// dart format on
