import 'dart:async';

import 'package:injectable/injectable.dart';
import 'package:weather_app/core/error/result.dart';
import 'package:weather_app/core/error/result_guard.dart';
import 'package:weather_app/core/monitoring/app_logger.dart';
import 'package:weather_app/core/utils/clock.dart';
import 'package:weather_app/features/favorites/data/datasources/favorites_local_data_source.dart';
import 'package:weather_app/features/favorites/domain/repositories/favorites_repository.dart';
import 'package:weather_app/features/location/domain/entities/city.dart';

/// [FavoritesRepository] over the Drift `favorites` table.
///
/// Cities match on exact lat/lon as geocoding returned them, not on the D7
/// rounding, which applies to the weather cache only.
@LazySingleton(as: FavoritesRepository)
class FavoritesRepositoryImpl implements FavoritesRepository {
  /// Creates a repository.
  new(this._local, this._clock, this._logger);

  final FavoritesLocalDataSource _local;
  final Clock _clock;
  final AppLogger _logger;

  @override
  Stream<bool> watchIsFavorite(City city) => _local
      .watchIsFavorite(city.lat, city.lon)
      .handleError(_logStreamError, test: _isException);

  @override
  Stream<int> watchCount() =>
      _local.watchCount().handleError(_logStreamError, test: _isException);

  @override
  Future<Result<int>> count() => guardResult(_local.count);

  @override
  Future<Result<void>> add(City city) => guardResult<void>(
    () => _local.insert(
      name: city.name,
      state: city.state,
      country: city.country,
      lat: city.lat,
      lon: city.lon,
      addedAt: _clock.now(),
    ),
  );

  @override
  Future<Result<void>> remove(City city) =>
      guardResult<void>(() => _local.delete(city.lat, city.lon));

  // A Stream<T> can't carry a Result, so a stream failure is logged and
  // swallowed: subscribers keep their last value. An Error is a bug and still
  // reaches the global handler, the same rule as guardResult.
  static bool _isException(dynamic e) => e is Exception;

  void _logStreamError(Object e, StackTrace stackTrace) =>
      _logger.error('Favourites stream failed', e, stackTrace);
}
