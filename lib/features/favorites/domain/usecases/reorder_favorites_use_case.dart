import 'package:injectable/injectable.dart';
import 'package:weather_app/core/error/result.dart';
import 'package:weather_app/features/favorites/domain/repositories/favorites_repository.dart';
import 'package:weather_app/features/location/domain/entities/city.dart';

/// Saves the order the user dragged the favourites into.
@injectable
class ReorderFavorites {
  /// Creates the use case.
  const new(this._repository);

  final FavoritesRepository _repository;

  /// Saves [ordered] as the new list order.
  Future<Result<void>> call(List<City> ordered) => _repository.reorder(ordered);
}
