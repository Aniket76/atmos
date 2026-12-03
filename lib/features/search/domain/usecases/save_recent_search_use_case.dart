import 'package:injectable/injectable.dart';
import 'package:weather_app/core/error/result.dart';
import 'package:weather_app/features/location/domain/entities/city.dart';
import 'package:weather_app/features/search/domain/repositories/recent_searches_repository.dart';

/// Remembers a city the user picked from Search.
@injectable
class SaveRecentSearch {
  /// Creates the use case.
  const new(this._repository);

  /// The single source of the "last 10" rule (CLAUDE.md).
  static const maxRecents = 10;

  final RecentSearchesRepository _repository;

  /// Saves [city] as the newest recent search, keeping at most [maxRecents].
  Future<Result<void>> call(City city) =>
      _repository.save(city, keep: maxRecents);
}
