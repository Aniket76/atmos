import 'package:injectable/injectable.dart';
import 'package:weather_app/features/favorites/domain/repositories/favorites_repository.dart';

/// Streams how many cities are saved, so the star can look disabled at the
/// limit before the user taps it.
@injectable
class WatchFavoritesCount {
  /// Creates the use case.
  const new(this._repository);

  final FavoritesRepository _repository;

  /// Emits the number of favourites, now and on every change.
  Stream<int> call() => _repository.watchCount();
}
