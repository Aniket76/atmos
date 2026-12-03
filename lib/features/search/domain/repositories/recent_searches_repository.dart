import 'package:weather_app/core/error/result.dart';
import 'package:weather_app/features/location/domain/entities/city.dart';
import 'package:weather_app/features/search/domain/entities/recent_search.dart';

/// The cities the user picked from Search, newest first.
abstract interface class RecentSearchesRepository {
  /// The newest [limit] recent searches, newest first.
  Future<Result<List<RecentSearch>>> recent({required int limit});

  /// Saves [city] as the newest recent search. A city that is already there
  /// (same lat/lon) moves to the top instead of being added twice. Only the
  /// newest [keep] stay.
  Future<Result<void>> save(City city, {required int keep});

  /// Removes every recent search.
  Future<Result<void>> clear();
}
