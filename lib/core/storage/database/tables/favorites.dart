// Drift's generator reads these getters at build time; they never run, so
// line coverage can't see them. The schema test
// (test/core/storage/database/app_database/migration_test.dart) checks what
// they declare against the committed snapshot instead.
// coverage:ignore-file
import 'package:drift/drift.dart';

/// The user's saved cities (F7), at most 10 (D6, enforced in a use case).
///
/// `sortOrder` is not here on purpose: it arrives in the v1 → v2 migration
/// (Phase 7). Never edit this v1 table in place; bump `schemaVersion` and add
/// a migration step instead.
@DataClassName('FavoriteRow')
class Favorites extends Table {
  /// Row id.
  IntColumn get id => integer().autoIncrement()();

  /// City name, as geocoding returned it.
  TextColumn get name => text()();

  /// State or region. Many places have none.
  TextColumn get state => text().nullable()();

  /// ISO 3166 country code, e.g. `IN`.
  TextColumn get country => text()();

  /// Latitude, as geocoding returned it (not rounded).
  RealColumn get lat => real()();

  /// Longitude, as geocoding returned it (not rounded).
  RealColumn get lon => real()();

  /// When the city was added.
  DateTimeColumn get addedAt => dateTime()();

  // One row per place, so a double tap on the star can't add a city twice.
  @override
  List<Set<Column<Object>>> get uniqueKeys => [
    {lat, lon},
  ];
}
