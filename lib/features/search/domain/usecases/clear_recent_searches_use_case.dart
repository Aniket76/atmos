import 'package:injectable/injectable.dart';
import 'package:weather_app/core/error/result.dart';
import 'package:weather_app/features/search/domain/repositories/recent_searches_repository.dart';

/// Removes every recent search ("Clear all").
@injectable
class ClearRecentSearches {
  /// Creates the use case.
  const new(this._repository);

  final RecentSearchesRepository _repository;

  /// Removes every recent search.
  Future<Result<void>> call() => _repository.clear();
}
