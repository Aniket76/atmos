import 'package:injectable/injectable.dart';
import 'package:weather_app/core/error/result.dart';
import 'package:weather_app/features/location/domain/entities/city.dart';
import 'package:weather_app/features/settings/domain/repositories/settings_repository.dart';

/// Reads the saved home city, the fallback when GPS is unavailable.
@injectable
class GetHomeCity {
  /// Creates the use case on [_repository].
  const new(this._repository);

  final SettingsRepository _repository;

  /// The home city, or `Success(null)` when none is saved.
  Future<Result<City?>> call() => _repository.getHomeCity();
}
