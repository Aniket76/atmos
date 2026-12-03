// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'forecast_response_dto.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$ForecastResponseDto {

@JsonKey(name: 'list') List<ForecastItemDto> get items; ForecastCityDto get city;
/// Create a copy of ForecastResponseDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ForecastResponseDtoCopyWith<ForecastResponseDto> get copyWith => _$ForecastResponseDtoCopyWithImpl<ForecastResponseDto>(this as ForecastResponseDto, _$identity);

  /// Serializes this ForecastResponseDto to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as ForecastResponseDto;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ForecastResponseDto&&const DeepCollectionEquality().equals(other.items, _this.items)&&(identical(other.city, _this.city) || other.city == _this.city));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as ForecastResponseDto;
  return Object.hash(runtimeType,const DeepCollectionEquality().hash(_this.items),_this.city);
}

@override
String toString() {
  final _this = this as ForecastResponseDto;
  return 'ForecastResponseDto(items: ${_this.items}, city: ${_this.city})';
}


}

/// @nodoc
abstract mixin class $ForecastResponseDtoCopyWith<$Res>  {
  factory $ForecastResponseDtoCopyWith(ForecastResponseDto value, $Res Function(ForecastResponseDto) _then) = _$ForecastResponseDtoCopyWithImpl;
@useResult
$Res call({
@JsonKey(name: 'list') List<ForecastItemDto> items, ForecastCityDto city
});


$ForecastCityDtoCopyWith<$Res> get city;

}
/// @nodoc
class _$ForecastResponseDtoCopyWithImpl<$Res>
    implements $ForecastResponseDtoCopyWith<$Res> {
  _$ForecastResponseDtoCopyWithImpl(this._self, this._then);

  final ForecastResponseDto _self;
  final $Res Function(ForecastResponseDto) _then;

/// Create a copy of ForecastResponseDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? items = null,Object? city = null,}) {
  return _then(ForecastResponseDto(
items: null == items ? _self.items : items // ignore: cast_nullable_to_non_nullable
as List<ForecastItemDto>,city: null == city ? _self.city : city // ignore: cast_nullable_to_non_nullable
as ForecastCityDto,
  ));
}
/// Create a copy of ForecastResponseDto
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ForecastCityDtoCopyWith<$Res> get city {
  
  return $ForecastCityDtoCopyWith<$Res>(_self.city, (value) {
    return _then(_self.copyWith(city: value));
  });
}
}



/// @nodoc
@JsonSerializable()

class _ForecastResponseDto implements ForecastResponseDto {
  const _ForecastResponseDto({@JsonKey(name: 'list') required  List<ForecastItemDto> items, required this.city}): _items = items;
  factory _ForecastResponseDto.fromJson(Map<String, dynamic> json) => _$ForecastResponseDtoFromJson(json);

 final  List<ForecastItemDto> _items;
@override@JsonKey(name: 'list') List<ForecastItemDto> get items {
  if (_items is EqualUnmodifiableListView) return _items;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_items);
}

@override final  ForecastCityDto city;

/// Create a copy of ForecastResponseDto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ForecastResponseDtoCopyWith<_ForecastResponseDto> get copyWith => __$ForecastResponseDtoCopyWithImpl<_ForecastResponseDto>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$ForecastResponseDtoToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ForecastResponseDto&&const DeepCollectionEquality().equals(other.items, _items)&&(identical(other.city, city) || other.city == city));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,const DeepCollectionEquality().hash(_items),city);
}

@override
String toString() {
    return 'ForecastResponseDto(items: $items, city: $city)';
}


}

/// @nodoc
abstract mixin class _$ForecastResponseDtoCopyWith<$Res> implements $ForecastResponseDtoCopyWith<$Res> {
  factory _$ForecastResponseDtoCopyWith(_ForecastResponseDto value, $Res Function(_ForecastResponseDto) _then) = __$ForecastResponseDtoCopyWithImpl;
@override @useResult
$Res call({
@JsonKey(name: 'list') List<ForecastItemDto> items, ForecastCityDto city
});


@override $ForecastCityDtoCopyWith<$Res> get city;

}
/// @nodoc
class __$ForecastResponseDtoCopyWithImpl<$Res>
    implements _$ForecastResponseDtoCopyWith<$Res> {
  __$ForecastResponseDtoCopyWithImpl(this._self, this._then);

  final _ForecastResponseDto _self;
  final $Res Function(_ForecastResponseDto) _then;

/// Create a copy of ForecastResponseDto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? items = null,Object? city = null,}) {
  return _then(_ForecastResponseDto(
items: null == items ? _self._items : items // ignore: cast_nullable_to_non_nullable
as List<ForecastItemDto>,city: null == city ? _self.city : city // ignore: cast_nullable_to_non_nullable
as ForecastCityDto,
  ));
}

/// Create a copy of ForecastResponseDto
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ForecastCityDtoCopyWith<$Res> get city {
  
  return $ForecastCityDtoCopyWith<$Res>(_self.city, (value) {
    return _then(_self.copyWith(city: value));
  });
}
}

// dart format on
