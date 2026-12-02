import 'package:weather_app/core/error/result.dart';
import 'package:weather_app/core/location/location_permission_status.dart';

/// The device's location: service status, permission and system settings.
///
/// Separate from the `GeocodingRepository` that F3 and F6 add, which turns
/// coordinates and names into cities over the network. F3 adds
/// `checkPermission()` and `getCurrentPosition()` here.
abstract interface class LocationRepository {
  /// Whether the device's location services are switched on.
  Future<Result<bool>> isServiceEnabled();

  /// Shows the system permission prompt when the platform still allows it,
  /// and returns the result.
  Future<Result<LocationPermissionStatus>> requestPermission();

  /// Opens this app's page in system settings. True when it opened.
  Future<Result<bool>> openAppSettings();

  /// Opens the system location settings. True when they opened.
  Future<Result<bool>> openLocationSettings();
}
