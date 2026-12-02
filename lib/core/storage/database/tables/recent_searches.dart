// Drift's generator reads these getters at build time; they never run, so
// line coverage can't see them. The schema test
// (test/core/storage/database/app_database/migration_test.dart) checks what
// they declare against the committed snapshot instead.
// coverage:ignore-file
import 'package:drift/drift.dart';

/// Cities the user picked from search results (F6). The search feature keeps
/// only the last 10.
@DataClassName('RecentSearchRow')
class RecentSearches extends Table {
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

  /// When the city was last picked. Picking it again updates this instead of
  /// adding a second row.
  DateTimeColumn get searchedAt => dateTime()();

  // One row per place: searching the same city again moves it to the top.
  @override
  List<Set<Column<Object>>> get uniqueKeys => [
    {lat, lon},
  ];
}
