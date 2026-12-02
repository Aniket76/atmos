// Drift's generator reads these getters at build time; they never run, so
// line coverage can't see them. The schema test
// (test/core/storage/database/app_database/migration_test.dart) checks what
// they declare against the committed snapshot instead.
// coverage:ignore-file
import 'package:drift/drift.dart';

/// One cached weather payload per place (D1), keyed by its rounded
/// coordinates (D7).
///
/// The city and the payload are stored as JSON so the cache keeps the API's
/// shape: the weather feature owns that format, and changing it never needs a
/// schema migration.
@DataClassName('CachedWeatherRow')
class CachedWeather extends Table {
  /// `"lat,lon"` rounded to 2 decimals (D7), e.g. `"28.61,77.21"`.
  TextColumn get cacheKey => text()();

  /// The `City` the payload is for, as JSON.
  TextColumn get cityJson => text()();

  /// Current weather, forecast and air quality, as JSON.
  TextColumn get payloadJson => text()();

  /// When the payload was fetched. Older than 10 minutes means stale (D1).
  DateTimeColumn get fetchedAt => dateTime()();

  @override
  Set<Column<Object>> get primaryKey => {cacheKey};
}
