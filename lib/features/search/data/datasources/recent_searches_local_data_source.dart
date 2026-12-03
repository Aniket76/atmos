import 'package:drift/drift.dart';
import 'package:injectable/injectable.dart';
import 'package:weather_app/core/error/exceptions.dart';
import 'package:weather_app/core/storage/database/app_database.dart';

/// Reads and writes the `recent_searches` table. The only class that touches
/// it.
@lazySingleton
class RecentSearchesLocalDataSource {
  /// Creates a data source on [_db].
  new(this._db);

  final AppDatabase _db;

  /// The newest [limit] rows, newest first.
  ///
  /// Throws a [CacheException] when the database can't be read.
  Future<List<RecentSearchRow>> newest({required int limit}) =>
      _guard('read', () => _newestFirst(limit).get());

  /// Saves a city as the newest row and trims the table to the newest [keep],
  /// in one transaction.
  ///
  /// Throws a [CacheException] when the database can't be written.
  Future<void> upsert({
    required String name,
    required String country,
    required double lat,
    required double lon,
    required DateTime searchedAt,
    required int keep,
    String? state,
  }) => _guard(
    'save',
    () => _db.transaction(() async {
      // The {lat, lon} unique key turns a repeat pick into an update, so the
      // city moves to the top without a second row.
      await _db
          .into(_db.recentSearches)
          .insert(
            RecentSearchesCompanion.insert(
              name: name,
              state: Value(state),
              country: country,
              lat: lat,
              lon: lon,
              searchedAt: searchedAt,
            ),
            onConflict: DoUpdate(
              (_) => RecentSearchesCompanion(
                name: Value(name),
                state: Value(state),
                country: Value(country),
                searchedAt: Value(searchedAt),
              ),
              target: [_db.recentSearches.lat, _db.recentSearches.lon],
            ),
          );
      final kept = await _newestFirst(keep).map((row) => row.id).get();
      await (_db.delete(
        _db.recentSearches,
      )..where((t) => t.id.isNotIn(kept))).go();
    }),
  );

  /// Deletes every row.
  ///
  /// Throws a [CacheException] when the database can't be written.
  Future<void> clear() =>
      _guard('clear', () => _db.delete(_db.recentSearches).go());

  /// Ties on the same millisecond break on id, so the order is stable.
  SimpleSelectStatement<$RecentSearchesTable, RecentSearchRow> _newestFirst(
    int limit,
  ) => _db.select(_db.recentSearches)
    ..orderBy([
      (t) => OrderingTerm.desc(t.searchedAt),
      (t) => OrderingTerm.desc(t.id),
    ])
    ..limit(limit);

  Future<T> _guard<T>(String action, Future<T> Function() run) async {
    try {
      return await run();
    } on Exception catch (e, stackTrace) {
      Error.throwWithStackTrace(
        CacheException('Could not $action recent searches: $e'),
        stackTrace,
      );
    }
  }
}
