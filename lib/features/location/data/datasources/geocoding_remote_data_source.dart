import 'package:injectable/injectable.dart';
import 'package:weather_app/core/error/exceptions.dart';
import 'package:weather_app/core/network/guard_request.dart';
import 'package:weather_app/features/location/data/datasources/geocoding_api.dart';
import 'package:weather_app/features/location/data/models/city_dto.dart';

/// Calls the geocoding endpoints and throws typed `AppException`s.
@lazySingleton
class GeocodingRemoteDataSource {
  /// Creates a data source on [_api].
  new(this._api);

  /// One result is enough: the nearest place names the position.
  static const reverseLimit = 1;

  /// OpenWeather's maximum for direct geocoding (spec Open question 2).
  static const directLimit = 5;

  final GeocodingApi _api;

  /// The place at [lat], [lon]. Throws a [NotFoundException] when there is
  /// none (open sea, for example).
  Future<CityDto> cityAt(double lat, double lon) async {
    final results = await guardRequest(
      () => _api.reverse(lat, lon, reverseLimit),
    );
    return results.firstOrNull ??
        (throw const NotFoundException('No place at these coordinates'));
  }

  /// Places matching [query]. An empty list is a valid answer, not a
  /// [NotFoundException].
  Future<List<CityDto>> search(String query) =>
      guardRequest(() => _api.direct(query, directLimit));
}
