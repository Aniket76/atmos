import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';
import 'package:injectable/injectable.dart';
import 'package:weather_app/core/storage/database/app_database.steps.dart';
import 'package:weather_app/core/storage/database/tables/cached_weather.dart';
import 'package:weather_app/core/storage/database/tables/favorites.dart';
import 'package:weather_app/core/storage/database/tables/recent_searches.dart';

part 'app_database.g.dart';

/// The app's SQLite database: the weather cache, favorites and recent
/// searches.
///
/// Only feature data sources use it. Each schema change bumps
/// [schemaVersion], adds a step to [migration] and gets a snapshot from
/// `dart run drift_dev make-migrations`, which the migration test checks.
@lazySingleton
@DriftDatabase(tables: [CachedWeather, Favorites, RecentSearches])
class AppDatabase extends _$AppDatabase {
  /// Creates a database on the executor [e]. Tests pass
  /// `NativeDatabase.memory()`.
  new(super.e);

  /// Opens `weather_app.sqlite` in the app documents directory.
  ///
  /// The file is opened lazily, on a background isolate, by the first query,
  /// so registering the database never delays the first frame.
  @factoryMethod
  factory open() => AppDatabase(driftDatabase(name: fileName));

  /// The file name, without the `.sqlite` extension.
  static const fileName = 'weather_app';

  @override
  int get schemaVersion => 2;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (m) => m.createAll(),
    onUpgrade: stepByStep(from1To2: _from1To2),
  );

  // Adds sortOrder and numbers existing rows in the order they were saved, so
  // the list a v1 user sees keeps its order. added_at is ISO-8601 UTC text
  // written by Clock, so text order is time order.
  static Future<void> _from1To2(Migrator m, Schema2 schema) async {
    await m.addColumn(schema.favorites, schema.favorites.sortOrder);
    await m.database.customStatement(
      'UPDATE favorites SET sort_order = (SELECT COUNT(*) FROM favorites f2 '
      'WHERE f2.added_at < favorites.added_at OR (f2.added_at = '
      'favorites.added_at AND f2.id < favorites.id))',
    );
  }

  @override
  @disposeMethod
  Future<void> close() => super.close();
}
