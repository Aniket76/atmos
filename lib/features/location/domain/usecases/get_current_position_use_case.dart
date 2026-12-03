import 'package:injectable/injectable.dart';
import 'package:weather_app/core/error/result.dart';
import 'package:weather_app/core/location/coordinates.dart';
import 'package:weather_app/features/location/domain/repositories/location_repository.dart';

/// Reads the device's position without ever prompting for permission.
@injectable
class GetCurrentPosition {
  /// Creates the use case on [_repository].
  const new(this._repository);

  final LocationRepository _repository;

  /// The position, or a location failure when it can't be read.
  Future<Result<Coordinates>> call() => _repository.getCurrentPosition();
}
