import 'package:freezed_annotation/freezed_annotation.dart';

part 'air_quality.freezed.dart';

/// Air quality at a place.
@freezed
abstract class AirQuality with _$AirQuality {
  /// Creates an air quality reading.
  const factory({
    /// The index, 1 (good) to 5 (very poor). The mapper clamps it.
    required int aqi,

    /// Fine particles in µg/m³.
    required double pm25,

    /// Coarse particles in µg/m³.
    required double pm10,

    /// Ozone in µg/m³.
    required double o3,

    /// Nitrogen dioxide in µg/m³.
    required double no2,

    /// Sulphur dioxide in µg/m³.
    required double so2,

    /// Carbon monoxide in µg/m³.
    required double co,
  }) = _AirQuality;
}
