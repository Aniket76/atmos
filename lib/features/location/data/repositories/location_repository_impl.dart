import 'package:injectable/injectable.dart';
import 'package:weather_app/core/error/result.dart';
import 'package:weather_app/core/error/result_guard.dart';
import 'package:weather_app/core/location/coordinates.dart';
import 'package:weather_app/core/location/location_permission_status.dart';
import 'package:weather_app/core/location/location_service.dart';
import 'package:weather_app/features/location/domain/repositories/location_repository.dart';

/// [LocationRepository] backed by the device's [LocationService].
///
/// There is no data source in between: [LocationService] already is the
/// device-side source and already throws typed `AppException`s, so a wrapper
/// would only forward calls.
@LazySingleton(as: LocationRepository)
class LocationRepositoryImpl implements LocationRepository {
  /// Creates a repository on [_service].
  new(this._service);

  final LocationService _service;

  @override
  Future<Result<bool>> isServiceEnabled() =>
      guardResult(_service.isServiceEnabled);

  @override
  Future<Result<LocationPermissionStatus>> requestPermission() =>
      guardResult(_service.requestPermission);

  @override
  Future<Result<bool>> openAppSettings() =>
      guardResult(_service.openAppSettings);

  @override
  Future<Result<bool>> openLocationSettings() =>
      guardResult(_service.openLocationSettings);

  @override
  Future<Result<Coordinates>> getCurrentPosition() =>
      guardResult(_service.getCurrentPosition);
}
