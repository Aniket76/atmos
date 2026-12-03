// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'weather_payload_dto.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$WeatherPayloadDto {

 CurrentWeatherDto get current; ForecastResponseDto get forecast; AirPollutionDto? get air;
/// Create a copy of WeatherPayloadDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$WeatherPayloadDtoCopyWith<WeatherPayloadDto> get copyWith => _$WeatherPayloadDtoCopyWithImpl<WeatherPayloadDto>(this as WeatherPayloadDto, _$identity);

  /// Serializes this WeatherPayloadDto to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as WeatherPayloadDto;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is WeatherPayloadDto&&(identical(other.current, _this.current) || other.current == _this.current)&&(identical(other.forecast, _this.forecast) || other.forecast == _this.forecast)&&(identical(other.air, _this.air) || other.air == _this.air));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as WeatherPayloadDto;
  return Object.hash(runtimeType,_this.current,_this.forecast,_this.air);
}

@override
String toString() {
  final _this = this as WeatherPayloadDto;
  return 'WeatherPayloadDto(current: ${_this.current}, forecast: ${_this.forecast}, air: ${_this.air})';
}


}

/// @nodoc
abstract mixin class $WeatherPayloadDtoCopyWith<$Res>  {
  factory $WeatherPayloadDtoCopyWith(WeatherPayloadDto value, $Res Function(WeatherPayloadDto) _then) = _$WeatherPayloadDtoCopyWithImpl;
@useResult
$Res call({
 CurrentWeatherDto current, ForecastResponseDto forecast, AirPollutionDto? air
});


$CurrentWeatherDtoCopyWith<$Res> get current;$ForecastResponseDtoCopyWith<$Res> get forecast;$AirPollutionDtoCopyWith<$Res>? get air;

}
/// @nodoc
class _$WeatherPayloadDtoCopyWithImpl<$Res>
    implements $WeatherPayloadDtoCopyWith<$Res> {
  _$WeatherPayloadDtoCopyWithImpl(this._self, this._then);

  final WeatherPayloadDto _self;
  final $Res Function(WeatherPayloadDto) _then;

/// Create a copy of WeatherPayloadDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? current = null,Object? forecast = null,Object? air = freezed,}) {
  return _then(WeatherPayloadDto(
current: null == current ? _self.current : current // ignore: cast_nullable_to_non_nullable
as CurrentWeatherDto,forecast: null == forecast ? _self.forecast : forecast // ignore: cast_nullable_to_non_nullable
as ForecastResponseDto,air: freezed == air ? _self.air : air // ignore: cast_nullable_to_non_nullable
as AirPollutionDto?,
  ));
}
/// Create a copy of WeatherPayloadDto
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$CurrentWeatherDtoCopyWith<$Res> get current {
  
  return $CurrentWeatherDtoCopyWith<$Res>(_self.current, (value) {
    return _then(_self.copyWith(current: value));
  });
}/// Create a copy of WeatherPayloadDto
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ForecastResponseDtoCopyWith<$Res> get forecast {
  
  return $ForecastResponseDtoCopyWith<$Res>(_self.forecast, (value) {
    return _then(_self.copyWith(forecast: value));
  });
}/// Create a copy of WeatherPayloadDto
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$AirPollutionDtoCopyWith<$Res>? get air {
    if (_self.air == null) {
    return null;
  }

  return $AirPollutionDtoCopyWith<$Res>(_self.air!, (value) {
    return _then(_self.copyWith(air: value));
  });
}
}



/// @nodoc
@JsonSerializable()

class _WeatherPayloadDto implements WeatherPayloadDto {
  const _WeatherPayloadDto({required this.current, required this.forecast, this.air});
  factory _WeatherPayloadDto.fromJson(Map<String, dynamic> json) => _$WeatherPayloadDtoFromJson(json);

@override final  CurrentWeatherDto current;
@override final  ForecastResponseDto forecast;
@override final  AirPollutionDto? air;

/// Create a copy of WeatherPayloadDto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$WeatherPayloadDtoCopyWith<_WeatherPayloadDto> get copyWith => __$WeatherPayloadDtoCopyWithImpl<_WeatherPayloadDto>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$WeatherPayloadDtoToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _WeatherPayloadDto&&(identical(other.current, current) || other.current == current)&&(identical(other.forecast, forecast) || other.forecast == forecast)&&(identical(other.air, air) || other.air == air));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,current,forecast,air);
}

@override
String toString() {
    return 'WeatherPayloadDto(current: $current, forecast: $forecast, air: $air)';
}


}

/// @nodoc
abstract mixin class _$WeatherPayloadDtoCopyWith<$Res> implements $WeatherPayloadDtoCopyWith<$Res> {
  factory _$WeatherPayloadDtoCopyWith(_WeatherPayloadDto value, $Res Function(_WeatherPayloadDto) _then) = __$WeatherPayloadDtoCopyWithImpl;
@override @useResult
$Res call({
 CurrentWeatherDto current, ForecastResponseDto forecast, AirPollutionDto? air
});


@override $CurrentWeatherDtoCopyWith<$Res> get current;@override $ForecastResponseDtoCopyWith<$Res> get forecast;@override $AirPollutionDtoCopyWith<$Res>? get air;

}
/// @nodoc
class __$WeatherPayloadDtoCopyWithImpl<$Res>
    implements _$WeatherPayloadDtoCopyWith<$Res> {
  __$WeatherPayloadDtoCopyWithImpl(this._self, this._then);

  final _WeatherPayloadDto _self;
  final $Res Function(_WeatherPayloadDto) _then;

/// Create a copy of WeatherPayloadDto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? current = null,Object? forecast = null,Object? air = freezed,}) {
  return _then(_WeatherPayloadDto(
current: null == current ? _self.current : current // ignore: cast_nullable_to_non_nullable
as CurrentWeatherDto,forecast: null == forecast ? _self.forecast : forecast // ignore: cast_nullable_to_non_nullable
as ForecastResponseDto,air: freezed == air ? _self.air : air // ignore: cast_nullable_to_non_nullable
as AirPollutionDto?,
  ));
}

/// Create a copy of WeatherPayloadDto
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$CurrentWeatherDtoCopyWith<$Res> get current {
  
  return $CurrentWeatherDtoCopyWith<$Res>(_self.current, (value) {
    return _then(_self.copyWith(current: value));
  });
}/// Create a copy of WeatherPayloadDto
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ForecastResponseDtoCopyWith<$Res> get forecast {
  
  return $ForecastResponseDtoCopyWith<$Res>(_self.forecast, (value) {
    return _then(_self.copyWith(forecast: value));
  });
}/// Create a copy of WeatherPayloadDto
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$AirPollutionDtoCopyWith<$Res>? get air {
    if (_self.air == null) {
    return null;
  }

  return $AirPollutionDtoCopyWith<$Res>(_self.air!, (value) {
    return _then(_self.copyWith(air: value));
  });
}
}

// dart format on
