import 'package:weather_app/core/location/coordinates.dart';
import 'package:weather_app/core/location/location_permission_status.dart';

/// The device's location: permission, service status and position.
///
/// The only way into location services. Data sources use it; Blocs and
/// widgets reach it through use cases.
abstract interface class LocationService {
  /// The current permission, without asking the user.
  Future<LocationPermissionStatus> checkPermission();

  /// Shows the system permission prompt when the platform still allows it,
  /// and returns the result. Returns [LocationPermissionStatus.deniedForever]
  /// at once if the user has blocked it.
  Future<LocationPermissionStatus> requestPermission();

  /// Whether the device's location services are switched on.
  Future<bool> isServiceEnabled();

  /// The device's approximate position. City-level accuracy is enough for
  /// weather, and it is faster and kinder to the battery.
  ///
  /// Never prompts. Throws `LocationServiceDisabledException`,
  /// `LocationPermissionDeniedException` or
  /// `LocationPermanentlyDeniedException` when it can't read the position.
  Future<Coordinates> getCurrentPosition();

  /// Opens this app's page in system settings. Returns whether it opened.
  Future<bool> openAppSettings();

  /// Opens the system location settings. Returns whether they opened.
  Future<bool> openLocationSettings();
}
