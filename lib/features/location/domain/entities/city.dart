import 'package:freezed_annotation/freezed_annotation.dart';

part 'city.freezed.dart';

/// A named place the app can show weather for.
///
/// Onboarding saves one as the home city. F3 (reverse geocoding) and F6
/// (search) reuse it.
@freezed
abstract class City with _$City {
  /// Creates a city called [name] at [lat], [lon].
  const factory({
    /// The display name, for example `Pune`.
    required String name,

    /// The ISO 3166 alpha-2 country code from geocoding, for example `IN`.
    required String country,

    /// Latitude in decimal degrees.
    required double lat,

    /// Longitude in decimal degrees.
    required double lon,

    /// The region or state, or null when geocoding has none.
    String? state,
  }) = _City;
}
