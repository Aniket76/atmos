import 'package:injectable/injectable.dart';
import 'package:weather_app/core/error/result.dart';
import 'package:weather_app/features/favorites/domain/entities/add_favorite_outcome.dart';
import 'package:weather_app/features/favorites/domain/repositories/favorites_repository.dart';
import 'package:weather_app/features/location/domain/entities/city.dart';

/// Saves a city unless the maximum is already saved (D6).
@injectable
class AddFavorite {
  /// Creates the use case.
  const new(this._repository);

  /// D6's single source: the ARB `{max}` and F7's counter read it.
  static const maxFavorites = 10;

  final FavoritesRepository _repository;

  /// Saves [city], or returns [AddFavoriteOutcome.limitReached] and writes
  /// nothing at the limit.
  ///
  /// A city that is already saved while at the limit also returns
  /// `limitReached`; the UI removes in that case instead.
  Future<Result<AddFavoriteOutcome>> call(City city) async {
    switch (await _repository.count()) {
      case Err(:final failure):
        return Result<AddFavoriteOutcome>.err(failure);
      case Success(:final value) when value >= maxFavorites:
        // Checked here, not only in the UI, so a stale count can't pass (D6).
        return const Result<AddFavoriteOutcome>.success(
          AddFavoriteOutcome.limitReached,
        );
      case Success():
        break;
    }
    return switch (await _repository.add(city)) {
      Success() => const Result<AddFavoriteOutcome>.success(
        AddFavoriteOutcome.added,
      ),
      Err(:final failure) => Result<AddFavoriteOutcome>.err(failure),
    };
  }
}
