import 'package:injectable/injectable.dart';
import 'package:weather_app/core/error/result.dart';
import 'package:weather_app/core/utils/units.dart';
import 'package:weather_app/features/settings/domain/repositories/settings_repository.dart';

/// Saves the units the app shows.
///
/// D2: presentation converts, so nothing is refetched.
@injectable
class UpdateUnits {
  /// Creates the use case on [_repository].
  const new(this._repository);

  final SettingsRepository _repository;

  /// Succeeds once [units] is saved, or returns the failure that stopped it.
  Future<Result<void>> call(Units units) => _repository.setUnits(units);
}
