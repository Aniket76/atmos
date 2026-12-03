import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:weather_app/core/location/coordinates.dart';
import 'package:weather_app/features/location/domain/entities/city.dart';

part 'location_source.freezed.dart';

/// Where Home gets its location from.
@freezed
sealed class LocationSource with _$LocationSource {
  /// The device's GPS position, which is used when it works.
  const factory device(Coordinates coordinates) = DeviceLocation;

  /// The saved home city, used when GPS cannot be read.
  const factory homeCity(City city) = HomeCityLocation;

  /// Neither is available: Home shows its empty state.
  const factory none() = NoLocation;
}
