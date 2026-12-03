import 'package:injectable/injectable.dart';
import 'package:weather_app/core/error/result.dart';
import 'package:weather_app/core/error/result_guard.dart';
import 'package:weather_app/core/monitoring/app_logger.dart';
import 'package:weather_app/core/utils/clock.dart';
import 'package:weather_app/features/location/domain/entities/city.dart';
import 'package:weather_app/features/search/data/datasources/recent_searches_local_data_source.dart';
import 'package:weather_app/features/search/data/mappers/recent_search_mapper.dart';
import 'package:weather_app/features/search/domain/entities/recent_search.dart';
import 'package:weather_app/features/search/domain/repositories/recent_searches_repository.dart';

/// [RecentSearchesRepository] over the Drift `recent_searches` table.
///
/// Cities match on exact lat/lon as geocoding returned them, not on the D7
/// rounding, which applies to the weather cache only.
@LazySingleton(as: RecentSearchesRepository)
class RecentSearchesRepositoryImpl implements RecentSearchesRepository {
  /// Creates a repository.
  new(this._local, this._clock, this._logger);

  final RecentSearchesLocalDataSource _local;
  final Clock _clock;
  final AppLogger _logger;

  @override
  Future<Result<List<RecentSearch>>> recent({required int limit}) async {
    final result = await guardResult(
      () async => [
        for (final row in await _local.newest(limit: limit)) row.toEntity(),
      ],
    );
    _logIfErr(result, 'Could not read recent searches');
    return result;
  }

  @override
  Future<Result<void>> save(City city, {required int keep}) async {
    final result = await guardResult<void>(
      () => _local.upsert(
        name: city.name,
        state: city.state,
        country: city.country,
        lat: city.lat,
        lon: city.lon,
        searchedAt: _clock.now(),
        keep: keep,
      ),
    );
    // The Bloc can't log and the UI shows nothing for a failed save, so the
    // failure is logged here.
    _logIfErr(result, 'Could not save a recent search');
    return result;
  }

  @override
  Future<Result<void>> clear() async {
    final result = await guardResult<void>(_local.clear);
    _logIfErr(result, 'Could not clear recent searches');
    return result;
  }

  void _logIfErr(Result<Object?> result, String message) {
    if (result case Err(:final failure)) _logger.error(message, failure);
  }
}
