import 'package:injectable/injectable.dart';
import 'package:weather_app/features/favorites/domain/entities/favorite_city.dart';
import 'package:weather_app/features/favorites/domain/repositories/favorites_repository.dart';

/// Follows the saved cities in the user's order.
@injectable
class WatchFavorites {
  /// Creates the use case.
  const new(this._repository);

  final FavoritesRepository _repository;

  /// Emits the saved cities in the user's order, now and on every change.
  Stream<List<FavoriteCity>> call() => _repository.watchAll();
}
