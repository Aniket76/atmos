import 'package:injectable/injectable.dart';
import 'package:weather_app/core/error/result.dart';
import 'package:weather_app/features/location/domain/entities/city.dart';
import 'package:weather_app/features/location/domain/repositories/geocoding_repository.dart';

/// Finds cities by name.
@injectable
class SearchCities {
  /// Creates the use case.
  const new(this._repository);

  final GeocodingRepository _repository;

  /// Cities matching [query] (trimmed). A blank query finds nothing and makes
  /// no request.
  ///
  /// No sorting or de-duplication: the API's order is kept (spec Q3).
  Future<Result<List<City>>> call(String query) {
    final trimmed = query.trim();
    if (trimmed.isEmpty) {
      return Future.value(const Result<List<City>>.success([]));
    }
    return _repository.search(trimmed);
  }
}
