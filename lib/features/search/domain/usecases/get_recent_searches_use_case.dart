import 'package:injectable/injectable.dart';
import 'package:weather_app/core/error/result.dart';
import 'package:weather_app/features/search/domain/entities/recent_search.dart';
import 'package:weather_app/features/search/domain/repositories/recent_searches_repository.dart';
import 'package:weather_app/features/search/domain/usecases/save_recent_search_use_case.dart';

/// Reads the recent searches Search shows when the field is empty.
@injectable
class GetRecentSearches {
  /// Creates the use case.
  const new(this._repository);

  final RecentSearchesRepository _repository;

  /// The newest recent searches, newest first.
  Future<Result<List<RecentSearch>>> call() =>
      _repository.recent(limit: SaveRecentSearch.maxRecents);
}
