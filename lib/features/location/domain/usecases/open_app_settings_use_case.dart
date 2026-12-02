import 'package:injectable/injectable.dart';
import 'package:weather_app/core/error/result.dart';
import 'package:weather_app/features/location/domain/repositories/location_repository.dart';

/// Opens this app's page in system settings, where a blocked location
/// permission can be changed.
@injectable
class OpenAppSettings {
  /// Creates the use case on [_repository].
  const new(this._repository);

  final LocationRepository _repository;

  /// True when the settings page opened.
  Future<Result<bool>> call() => _repository.openAppSettings();
}
