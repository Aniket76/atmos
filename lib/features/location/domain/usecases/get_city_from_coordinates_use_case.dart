import 'package:injectable/injectable.dart';
import 'package:weather_app/core/error/result.dart';
import 'package:weather_app/core/location/coordinates.dart';
import 'package:weather_app/features/location/domain/entities/city.dart';
import 'package:weather_app/features/location/domain/repositories/geocoding_repository.dart';

/// Names the place at a pair of coordinates (reverse geocoding).
@injectable
class GetCityFromCoordinates {
  /// Creates the use case on [_repository].
  const new(this._repository);

  final GeocodingRepository _repository;

  /// The city at [coordinates].
  Future<Result<City>> call(Coordinates coordinates) =>
      _repository.cityAt(coordinates);
}
