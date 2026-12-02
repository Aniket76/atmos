import 'package:injectable/injectable.dart';
import 'package:weather_app/core/error/result.dart';
import 'package:weather_app/features/location/domain/entities/city.dart';
import 'package:weather_app/features/settings/domain/repositories/settings_repository.dart';

/// Saves the city the app shows when location is off.
@injectable
class SetHomeCity {
  /// Creates the use case on [_repository].
  const new(this._repository);

  final SettingsRepository _repository;

  /// Succeeds once [city] is saved, or returns the failure that stopped it.
  Future<Result<void>> call(City city) => _repository.setHomeCity(city);
}
