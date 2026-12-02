import 'dart:async';

import 'package:geolocator/geolocator.dart'
    hide LocationServiceDisabledException;
import 'package:geolocator/geolocator.dart'
    as geolocator
    show LocationServiceDisabledException;
import 'package:injectable/injectable.dart';
import 'package:weather_app/core/error/exceptions.dart';
import 'package:weather_app/core/location/coordinates.dart';
import 'package:weather_app/core/location/location_permission_status.dart';
import 'package:weather_app/core/location/location_service.dart';

/// [LocationService] backed by geolocator.
@LazySingleton(as: LocationService)
class GeolocatorLocationService implements LocationService {
  /// Creates a service that talks to [_geolocator].
  new(this._geolocator);

  final GeolocatorPlatform _geolocator;

  /// How long to wait for a fresh fix before falling back to the last known
  /// position. Indoors, or on an emulator, a fix may never arrive.
  static const fixTimeLimit = Duration(seconds: 15);

  /// Low accuracy: about city level (D7 rounds to ~1 km anyway), from Wi-Fi
  /// and cell towers instead of GPS. Matches the coarse-only permission.
  static const LocationAccuracy accuracy = LocationAccuracy.low;

  @override
  Future<LocationPermissionStatus> checkPermission() async =>
      _statusOf(await _geolocator.checkPermission());

  @override
  Future<LocationPermissionStatus> requestPermission() async =>
      _statusOf(await _geolocator.requestPermission());

  @override
  Future<bool> isServiceEnabled() => _geolocator.isLocationServiceEnabled();

  @override
  Future<Coordinates> getCurrentPosition() async {
    if (!await isServiceEnabled()) {
      throw const LocationServiceDisabledException();
    }
    switch (await checkPermission()) {
      case LocationPermissionStatus.granted:
        break;
      case LocationPermissionStatus.denied:
        throw const LocationPermissionDeniedException();
      case LocationPermissionStatus.deniedForever:
        throw const LocationPermanentlyDeniedException();
    }

    try {
      final position = await _geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: accuracy,
          timeLimit: fixTimeLimit,
        ),
      );
      return _coordinatesOf(position);
    } on TimeoutException {
      final lastKnown = await _geolocator.getLastKnownPosition();
      if (lastKnown == null) rethrow;
      return _coordinatesOf(lastKnown);
    } on geolocator.LocationServiceDisabledException catch (e, stackTrace) {
      // Switched off between the check above and the fix.
      Error.throwWithStackTrace(
        LocationServiceDisabledException(e.toString()),
        stackTrace,
      );
    } on PermissionDeniedException catch (e, stackTrace) {
      // Revoked between the check above and the fix.
      Error.throwWithStackTrace(
        LocationPermissionDeniedException(e.toString()),
        stackTrace,
      );
    }
  }

  @override
  Future<bool> openAppSettings() => _geolocator.openAppSettings();

  @override
  Future<bool> openLocationSettings() => _geolocator.openLocationSettings();

  static Coordinates _coordinatesOf(Position position) =>
      Coordinates(lat: position.latitude, lon: position.longitude);

  static LocationPermissionStatus _statusOf(LocationPermission permission) =>
      switch (permission) {
        LocationPermission.always ||
        LocationPermission.whileInUse => LocationPermissionStatus.granted,
        // `unableToDetermine` is web-only; treat it as "ask again".
        LocationPermission.denied ||
        LocationPermission.unableToDetermine => LocationPermissionStatus.denied,
        LocationPermission.deniedForever =>
          LocationPermissionStatus.deniedForever,
      };
}
