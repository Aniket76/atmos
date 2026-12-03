import 'package:injectable/injectable.dart';
import 'package:weather_app/core/error/result.dart';
import 'package:weather_app/features/favorites/domain/entities/add_favorite_outcome.dart';
import 'package:weather_app/features/favorites/domain/entities/favorite_city.dart';
import 'package:weather_app/features/favorites/domain/repositories/favorites_repository.dart';
import 'package:weather_app/features/favorites/domain/usecases/add_favorite_use_case.dart';

/// Puts back a favourite removed moments ago (Undo), at its old place and
/// with its old `addedAt`, unless the maximum is saved (D6).
@injectable
class RestoreFavorite {
  /// Creates the use case.
  const new(this._repository);

  final FavoritesRepository _repository;

  /// Restores [favorite], or returns [AddFavoriteOutcome.limitReached] and
  /// writes nothing at the limit.
  Future<Result<AddFavoriteOutcome>> call(FavoriteCity favorite) async {
    switch (await _repository.count()) {
      case Err(:final failure):
        return Result<AddFavoriteOutcome>.err(failure);
      case Success(:final value) when value >= AddFavorite.maxFavorites:
        // Another city may have been saved since the removal (D6).
        return const Result<AddFavoriteOutcome>.success(
          AddFavoriteOutcome.limitReached,
        );
      case Success():
        break;
    }
    return switch (await _repository.restore(favorite)) {
      Success() => const Result<AddFavoriteOutcome>.success(
        AddFavoriteOutcome.added,
      ),
      Err(:final failure) => Result<AddFavoriteOutcome>.err(failure),
    };
  }
}
