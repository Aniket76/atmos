import 'package:injectable/injectable.dart';
import 'package:weather_app/features/favorites/domain/repositories/favorites_repository.dart';
import 'package:weather_app/features/location/domain/entities/city.dart';

/// Streams whether a city is saved, so the star follows the database live
/// instead of its own taps.
@injectable
class WatchIsFavorite {
  /// Creates the use case.
  const new(this._repository);

  final FavoritesRepository _repository;

  /// Emits whether [city] is a favourite, now and on every change.
  Stream<bool> call(City city) => _repository.watchIsFavorite(city);
}
