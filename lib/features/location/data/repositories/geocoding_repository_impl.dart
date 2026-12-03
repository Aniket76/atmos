import 'package:injectable/injectable.dart';
import 'package:weather_app/core/error/result.dart';
import 'package:weather_app/core/error/result_guard.dart';
import 'package:weather_app/core/location/coordinates.dart';
import 'package:weather_app/features/location/data/datasources/geocoding_remote_data_source.dart';
import 'package:weather_app/features/location/data/mappers/city_mapper.dart';
import 'package:weather_app/features/location/domain/entities/city.dart';
import 'package:weather_app/features/location/domain/repositories/geocoding_repository.dart';

/// [GeocodingRepository] over the OpenWeather geocoding API.
@LazySingleton(as: GeocodingRepository)
class GeocodingRepositoryImpl implements GeocodingRepository {
  /// Creates a repository on [_remote].
  new(this._remote);

  final GeocodingRemoteDataSource _remote;

  @override
  Future<Result<City>> cityAt(Coordinates coordinates) => guardResult(
    () async =>
        (await _remote.cityAt(coordinates.lat, coordinates.lon)).toEntity(),
  );

  @override
  Future<Result<List<City>>> search(String query) => guardResult(
    () async => [for (final dto in await _remote.search(query)) dto.toEntity()],
  );
}
