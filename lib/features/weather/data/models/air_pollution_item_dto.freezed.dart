// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'air_pollution_item_dto.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$AirPollutionItemDto {

 AirMainDto get main; AirComponentsDto get components;
/// Create a copy of AirPollutionItemDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$AirPollutionItemDtoCopyWith<AirPollutionItemDto> get copyWith => _$AirPollutionItemDtoCopyWithImpl<AirPollutionItemDto>(this as AirPollutionItemDto, _$identity);

  /// Serializes this AirPollutionItemDto to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as AirPollutionItemDto;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is AirPollutionItemDto&&(identical(other.main, _this.main) || other.main == _this.main)&&(identical(other.components, _this.components) || other.components == _this.components));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as AirPollutionItemDto;
  return Object.hash(runtimeType,_this.main,_this.components);
}

@override
String toString() {
  final _this = this as AirPollutionItemDto;
  return 'AirPollutionItemDto(main: ${_this.main}, components: ${_this.components})';
}


}

/// @nodoc
abstract mixin class $AirPollutionItemDtoCopyWith<$Res>  {
  factory $AirPollutionItemDtoCopyWith(AirPollutionItemDto value, $Res Function(AirPollutionItemDto) _then) = _$AirPollutionItemDtoCopyWithImpl;
@useResult
$Res call({
 AirMainDto main, AirComponentsDto components
});


$AirMainDtoCopyWith<$Res> get main;$AirComponentsDtoCopyWith<$Res> get components;

}
/// @nodoc
class _$AirPollutionItemDtoCopyWithImpl<$Res>
    implements $AirPollutionItemDtoCopyWith<$Res> {
  _$AirPollutionItemDtoCopyWithImpl(this._self, this._then);

  final AirPollutionItemDto _self;
  final $Res Function(AirPollutionItemDto) _then;

/// Create a copy of AirPollutionItemDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? main = null,Object? components = null,}) {
  return _then(AirPollutionItemDto(
main: null == main ? _self.main : main // ignore: cast_nullable_to_non_nullable
as AirMainDto,components: null == components ? _self.components : components // ignore: cast_nullable_to_non_nullable
as AirComponentsDto,
  ));
}
/// Create a copy of AirPollutionItemDto
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$AirMainDtoCopyWith<$Res> get main {
  
  return $AirMainDtoCopyWith<$Res>(_self.main, (value) {
    return _then(_self.copyWith(main: value));
  });
}/// Create a copy of AirPollutionItemDto
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$AirComponentsDtoCopyWith<$Res> get components {
  
  return $AirComponentsDtoCopyWith<$Res>(_self.components, (value) {
    return _then(_self.copyWith(components: value));
  });
}
}



/// @nodoc
@JsonSerializable()

class _AirPollutionItemDto implements AirPollutionItemDto {
  const _AirPollutionItemDto({required this.main, required this.components});
  factory _AirPollutionItemDto.fromJson(Map<String, dynamic> json) => _$AirPollutionItemDtoFromJson(json);

@override final  AirMainDto main;
@override final  AirComponentsDto components;

/// Create a copy of AirPollutionItemDto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$AirPollutionItemDtoCopyWith<_AirPollutionItemDto> get copyWith => __$AirPollutionItemDtoCopyWithImpl<_AirPollutionItemDto>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$AirPollutionItemDtoToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _AirPollutionItemDto&&(identical(other.main, main) || other.main == main)&&(identical(other.components, components) || other.components == components));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,main,components);
}

@override
String toString() {
    return 'AirPollutionItemDto(main: $main, components: $components)';
}


}

/// @nodoc
abstract mixin class _$AirPollutionItemDtoCopyWith<$Res> implements $AirPollutionItemDtoCopyWith<$Res> {
  factory _$AirPollutionItemDtoCopyWith(_AirPollutionItemDto value, $Res Function(_AirPollutionItemDto) _then) = __$AirPollutionItemDtoCopyWithImpl;
@override @useResult
$Res call({
 AirMainDto main, AirComponentsDto components
});


@override $AirMainDtoCopyWith<$Res> get main;@override $AirComponentsDtoCopyWith<$Res> get components;

}
/// @nodoc
class __$AirPollutionItemDtoCopyWithImpl<$Res>
    implements _$AirPollutionItemDtoCopyWith<$Res> {
  __$AirPollutionItemDtoCopyWithImpl(this._self, this._then);

  final _AirPollutionItemDto _self;
  final $Res Function(_AirPollutionItemDto) _then;

/// Create a copy of AirPollutionItemDto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? main = null,Object? components = null,}) {
  return _then(_AirPollutionItemDto(
main: null == main ? _self.main : main // ignore: cast_nullable_to_non_nullable
as AirMainDto,components: null == components ? _self.components : components // ignore: cast_nullable_to_non_nullable
as AirComponentsDto,
  ));
}

/// Create a copy of AirPollutionItemDto
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$AirMainDtoCopyWith<$Res> get main {
  
  return $AirMainDtoCopyWith<$Res>(_self.main, (value) {
    return _then(_self.copyWith(main: value));
  });
}/// Create a copy of AirPollutionItemDto
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$AirComponentsDtoCopyWith<$Res> get components {
  
  return $AirComponentsDtoCopyWith<$Res>(_self.components, (value) {
    return _then(_self.copyWith(components: value));
  });
}
}

// dart format on
