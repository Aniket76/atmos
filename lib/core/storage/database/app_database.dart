import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';
import 'package:injectable/injectable.dart';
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
  int get schemaVersion => 1;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (m) => m.createAll(),
    // Phase 7 adds `onUpgrade: stepByStep(from1To2: …)` for favorites'
    // sortOrder, built from the generated `app_database.steps.dart`.
  );

  @override
  @disposeMethod
  Future<void> close() => super.close();
}
