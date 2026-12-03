import 'package:weather_app/core/error/result.dart';
import 'package:weather_app/core/location/coordinates.dart';
import 'package:weather_app/features/location/domain/entities/city.dart';

/// Turns coordinates into places, and names into places, over the network.
abstract interface class GeocodingRepository {
  /// The place at [coordinates], or a `NotFoundFailure` when geocoding knows
  /// none.
  Future<Result<City>> cityAt(Coordinates coordinates);

  /// Cities whose name matches [query], in the API's order. An empty list
  /// when there are none.
  Future<Result<List<City>>> search(String query);
}
