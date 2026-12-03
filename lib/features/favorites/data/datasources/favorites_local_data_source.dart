import 'package:drift/drift.dart';
import 'package:injectable/injectable.dart';
import 'package:weather_app/core/error/exceptions.dart';
import 'package:weather_app/core/storage/database/app_database.dart';

/// Reads, writes and watches the saved cities and keeps the user's order. The
/// only class that touches the `favorites` table.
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

  /// Emits every row ordered by `sortOrder`, then `addedAt`, then `id`, now
  /// and on every change.
  ///
  /// Errors are not wrapped: the repository handles stream errors.
  Stream<List<FavoriteRow>> watchAll() => _ordered().watch();

  /// Saves a city at the end of the list (highest `sortOrder` + 1).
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
    () => _db.transaction(() async {
      final next = await _nextSortOrder();
      await _db
          .into(_db.favorites)
          .insert(
            FavoritesCompanion.insert(
              name: name,
              country: country,
              lat: lat,
              lon: lon,
              addedAt: addedAt,
              state: Value(state),
              sortOrder: Value(next),
            ),
            // A duplicate (lat, lon) is a no-op through the unique key, so a
            // double tap can't add a city twice.
            mode: InsertMode.insertOrIgnore,
          );
    }),
  );

  /// Numbers the rows 0…n-1 in the order of [ordered].
  ///
  /// Cities not saved are ignored; saved cities missing from [ordered] keep
  /// their relative order after it.
  ///
  /// Throws a [CacheException] when the database can't be written.
  Future<void> reorder(List<({double lat, double lon})> ordered) => _guard(
    'reorder',
    () => _db.transaction(() async {
      final rows = await _ordered().get();
      final byPlace = {for (final r in rows) (r.lat, r.lon): r};
      final listed = <FavoriteRow>{
        for (final p in ordered) ?byPlace[(p.lat, p.lon)],
      };
      final next = [
        ...listed,
        for (final r in rows)
          if (!listed.contains(r)) r,
      ];
      for (final (index, row) in next.indexed) {
        if (row.sortOrder == index) continue;
        await (_db.update(_db.favorites)..where((t) => t.id.equals(row.id)))
            .write(FavoritesCompanion(sortOrder: Value(index)));
      }
    }),
  );

  /// Puts a removed city back at [sortOrder], moving the rows at or after it
  /// down by one. Does nothing when the city is already saved.
  ///
  /// Throws a [CacheException] when the database can't be written.
  Future<void> restore({
    required String name,
    required String country,
    required double lat,
    required double lon,
    required DateTime addedAt,
    required int sortOrder,
    String? state,
  }) => _guard(
    'restore',
    () => _db.transaction(() async {
      final saved = await (_db.select(
        _db.favorites,
      )..where((t) => t.lat.equals(lat) & t.lon.equals(lon))).getSingleOrNull();
      if (saved != null) return;
      await _db.customUpdate(
        'UPDATE favorites SET sort_order = sort_order + 1 '
        'WHERE sort_order >= ?',
        variables: [Variable.withInt(sortOrder)],
        updates: {_db.favorites},
      );
      await _db
          .into(_db.favorites)
          .insert(
            FavoritesCompanion.insert(
              name: name,
              country: country,
              lat: lat,
              lon: lon,
              addedAt: addedAt,
              state: Value(state),
              sortOrder: Value(sortOrder),
            ),
          );
    }),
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

  SimpleSelectStatement<$FavoritesTable, FavoriteRow> _ordered() =>
      _db.select(_db.favorites)..orderBy([
        (t) => OrderingTerm.asc(t.sortOrder),
        (t) => OrderingTerm.asc(t.addedAt),
        (t) => OrderingTerm.asc(t.id),
      ]);

  Future<int> _nextSortOrder() async {
    final highest = _db.favorites.sortOrder.max();
    final row = await (_db.selectOnly(
      _db.favorites,
    )..addColumns([highest])).getSingle();
    return (row.read(highest) ?? -1) + 1;
  }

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
