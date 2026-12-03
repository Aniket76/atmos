import 'package:weather_app/core/error/result.dart';
import 'package:weather_app/core/location/coordinates.dart';
import 'package:weather_app/features/location/domain/entities/city.dart';

/// Turns coordinates into places over the network. F6 adds name search.
abstract interface class GeocodingRepository {
  /// The place at [coordinates], or a `NotFoundFailure` when geocoding knows
  /// none.
  Future<Result<City>> cityAt(Coordinates coordinates);
}
