import 'package:injectable/injectable.dart';
import 'package:weather_app/core/error/result.dart';
import 'package:weather_app/features/weather/domain/repositories/weather_repository.dart';

/// Deletes every cached weather snapshot (Settings → Developer, dev flavor).
///
/// The next load of any place starts with its skeleton and fetches (D1).
@injectable
class ClearWeatherCache {
  /// Creates the use case on [_repository].
  const new(this._repository);

  final WeatherRepository _repository;

  /// Succeeds once the cache is empty, or returns the failure that stopped it.
  Future<Result<void>> call() => _repository.clearCache();
}
