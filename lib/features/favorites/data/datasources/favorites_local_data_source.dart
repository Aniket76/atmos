import 'package:drift/drift.dart';
import 'package:injectable/injectable.dart';
import 'package:weather_app/core/error/exceptions.dart';
import 'package:weather_app/core/storage/database/app_database.dart';

/// Reads, writes and watches the saved cities. The only class that touches
/// the `favorites` table.
@lazySingleton
class FavoritesLocalDataSource {
  /// Creates a data source on [_db].
  new(this._db);

  final AppDatabase _db;

  /// Emits whether a row exists at exactly [lat], [lon], now and on every
  /// change.
  ///
  /// Errors are not wrapped: the repository handles stream errors.
  Stream<bool> watchIsFavorite(double lat, double lon) =>
      (_db.select(_db.favorites)
            ..where((t) => t.lat.equals(lat) & t.lon.equals(lon)))
          .watch()
          .map((rows) => rows.isNotEmpty)
          .distinct();

  /// Emits the number of rows, now and on every change.
  ///
  /// Errors are not wrapped: the repository handles stream errors.
  Stream<int> watchCount() => _countQuery().watchSingle().distinct();

  /// The number of rows.
  ///
  /// Throws a [CacheException] when the database can't be read.
  Future<int> count() => _guard('count', () => _countQuery().getSingle());

  /// Saves a city.
  ///
  /// Throws a [CacheException] when the database can't be written.
  Future<void> insert({
    required String name,
    required String country,
    required double lat,
    required double lon,
    required DateTime addedAt,
    String? state,
  }) => _guard(
    'save',
    () => _db
        .into(_db.favorites)
        .insert(
          FavoritesCompanion.insert(
            name: name,
            country: country,
            lat: lat,
            lon: lon,
            addedAt: addedAt,
            state: Value(state),
          ),
          // A duplicate (lat, lon) is a no-op through the unique key, so a
          // double tap can't add a city twice.
          mode: InsertMode.insertOrIgnore,
        ),
  );

  /// Deletes the row at exactly [lat], [lon]. Does nothing when there is none.
  ///
  /// Throws a [CacheException] when the database can't be written.
  Future<void> delete(double lat, double lon) => _guard(
    'remove',
    () => (_db.delete(
      _db.favorites,
    )..where((t) => t.lat.equals(lat) & t.lon.equals(lon))).go(),
  );

  Selectable<int> _countQuery() {
    final count = _db.favorites.id.count();
    return (_db.selectOnly(
      _db.favorites,
    )..addColumns([count])).map((row) => row.read(count)!);
  }

  Future<T> _guard<T>(String action, Future<T> Function() run) async {
    try {
      return await run();
    } on Exception catch (e, stackTrace) {
      Error.throwWithStackTrace(
        CacheException('Could not $action favourites: $e'),
        stackTrace,
      );
    }
  }
}
