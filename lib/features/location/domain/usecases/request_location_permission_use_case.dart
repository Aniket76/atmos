import 'package:injectable/injectable.dart';
import 'package:weather_app/core/error/failures.dart';
import 'package:weather_app/core/error/result.dart';
import 'package:weather_app/core/location/location_permission_status.dart';
import 'package:weather_app/features/location/domain/repositories/location_repository.dart';

/// Asks the user for location access.
///
/// Location services are checked first: on iOS, a request with services off
/// may show no prompt and report a misleading status, so the user would get no
/// useful feedback.
@injectable
class RequestLocationPermission {
  /// Creates the use case on [_repository].
  const new(this._repository);

  final LocationRepository _repository;

  /// Succeeds when access is granted. Otherwise returns
  /// [LocationServiceDisabledFailure], [LocationPermissionDeniedFailure],
  /// [LocationPermanentlyDeniedFailure] or the failure that stopped the
  /// request.
  Future<Result<void>> call() async {
    switch (await _repository.isServiceEnabled()) {
      case Success(value: false):
        return const Result<void>.err(Failure.locationServiceDisabled());
      case Err(:final failure):
        return Result<void>.err(failure);
      case Success(value: true):
        break;
    }
    return switch (await _repository.requestPermission()) {
      Success(value: LocationPermissionStatus.granted) =>
        const Result<void>.success(null),
      Success(value: LocationPermissionStatus.denied) => const Result<void>.err(
        Failure.locationPermissionDenied(),
      ),
      Success(value: LocationPermissionStatus.deniedForever) =>
        const Result<void>.err(Failure.locationPermanentlyDenied()),
      Err(:final failure) => Result<void>.err(failure),
    };
  }
}
