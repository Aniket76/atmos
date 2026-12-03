import 'package:injectable/injectable.dart';
import 'package:weather_app/core/error/result.dart';
import 'package:weather_app/features/favorites/domain/repositories/favorites_repository.dart';
import 'package:weather_app/features/location/domain/entities/city.dart';

/// Removes a saved city. Removing is always allowed, even at the limit.
@injectable
class RemoveFavorite {
  /// Creates the use case.
  const new(this._repository);

  final FavoritesRepository _repository;

  /// Removes [city]; succeeds when it wasn't saved.
  Future<Result<void>> call(City city) => _repository.remove(city);
}
