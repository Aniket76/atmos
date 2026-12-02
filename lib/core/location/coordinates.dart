import 'package:freezed_annotation/freezed_annotation.dart';

part 'coordinates.freezed.dart';

/// A point on Earth, in decimal degrees.
///
/// Pure Dart, so domain use cases can take and return it.
@freezed
abstract class Coordinates with _$Coordinates {
  /// Creates a point at [lat], [lon].
  const factory({required double lat, required double lon}) = _Coordinates;
}
