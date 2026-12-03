import 'package:injectable/injectable.dart';
import 'package:weather_app/core/error/exceptions.dart';
import 'package:weather_app/core/storage/database/app_database.dart';

/// Reads and writes the weather cache (D1). The only class that touches the
/// `cached_weather` table.
@lazySingleton
class WeatherLocalDataSource {
  /// Creates a data source on [_db].
  new(this._db);

  final AppDatabase _db;

  /// The row cached under [key], or null when there is none.
  ///
  /// Throws a [CacheException] when the database can't be read.
  Future<CachedWeatherRow?> read(String key) => _guard(
    'read',
    () => (_db.select(
      _db.cachedWeather,
    )..where((t) => t.cacheKey.equals(key))).getSingleOrNull(),
  );

  /// Saves a row under [key], replacing any earlier one.
  ///
  /// Throws a [CacheException] when the database can't be written.
  Future<void> write({
    required String key,
    required String cityJson,
    required String payloadJson,
    required DateTime fetchedAt,
  }) => _guard(
    'write',
    () => _db
        .into(_db.cachedWeather)
        .insertOnConflictUpdate(
          CachedWeatherCompanion.insert(
            cacheKey: key,
            cityJson: cityJson,
            payloadJson: payloadJson,
            fetchedAt: fetchedAt,
          ),
        ),
  );

  Future<T> _guard<T>(String action, Future<T> Function() run) async {
    try {
      return await run();
    } on Exception catch (e, stackTrace) {
      Error.throwWithStackTrace(
        CacheException('Could not $action cached weather: $e'),
        stackTrace,
      );
    }
  }
}
