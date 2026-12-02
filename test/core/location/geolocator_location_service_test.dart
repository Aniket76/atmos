import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:geolocator/geolocator.dart'
    hide LocationServiceDisabledException;
import 'package:geolocator/geolocator.dart'
    as geolocator
    show LocationServiceDisabledException;
import 'package:mocktail/mocktail.dart';
import 'package:weather_app/core/error/exceptions.dart';
import 'package:weather_app/core/location/coordinates.dart';
import 'package:weather_app/core/location/geolocator_location_service.dart';
import 'package:weather_app/core/location/location_permission_status.dart';

class _MockGeolocator extends Mock implements GeolocatorPlatform;

Position _position(double lat, double lon) => Position(
  latitude: lat,
  longitude: lon,
  timestamp: DateTime.utc(2026, 12, 2),
  accuracy: 1200,
  altitude: 0,
  altitudeAccuracy: 0,
  heading: 0,
  headingAccuracy: 0,
  speed: 0,
  speedAccuracy: 0,
);

void main() {
  late _MockGeolocator geo;
  late GeolocatorLocationService service;

  setUpAll(() => registerFallbackValue(const LocationSettings()));

  setUp(() {
    geo = _MockGeolocator();
    service = GeolocatorLocationService(geo);
  });

  const permissionCases = {
    LocationPermission.always: LocationPermissionStatus.granted,
    LocationPermission.whileInUse: LocationPermissionStatus.granted,
    LocationPermission.denied: LocationPermissionStatus.denied,
    LocationPermission.unableToDetermine: LocationPermissionStatus.denied,
    LocationPermission.deniedForever: LocationPermissionStatus.deniedForever,
  };

  group('checkPermission', () {
    for (final MapEntry(key: permission, value: status)
        in permissionCases.entries) {
      test('maps ${permission.name} to ${status.name}', () async {
        when(() => geo.checkPermission()).thenAnswer((_) async => permission);

        expect(await service.checkPermission(), status);
        verifyNever(() => geo.requestPermission());
      });
    }
  });

  group('requestPermission', () {
    for (final MapEntry(key: permission, value: status)
        in permissionCases.entries) {
      test('maps ${permission.name} to ${status.name}', () async {
        when(() => geo.requestPermission()).thenAnswer((_) async => permission);

        expect(await service.requestPermission(), status);
      });
    }
  });

  group('isServiceEnabled', () {
    test('asks the plugin', () async {
      when(() => geo.isLocationServiceEnabled()).thenAnswer((_) async => false);

      expect(await service.isServiceEnabled(), isFalse);
    });
  });

  group('getCurrentPosition', () {
    void givenReady() {
      when(() => geo.isLocationServiceEnabled()).thenAnswer((_) async => true);
      when(() => geo.checkPermission())
          .thenAnswer((_) async => LocationPermission.whileInUse);
    }

    void givenFix(Future<Position> Function() answer) => when(
      () => geo.getCurrentPosition(
        locationSettings: any(named: 'locationSettings'),
      ),
    ).thenAnswer((_) => answer());

    test('returns the fix as coordinates', () async {
      givenReady();
      givenFix(() async => _position(28.6139, 77.209));

      expect(
        await service.getCurrentPosition(),
        const Coordinates(lat: 28.6139, lon: 77.209),
      );
    });

    test('asks for low accuracy with a time limit', () async {
      givenReady();
      givenFix(() async => _position(1, 2));

      await service.getCurrentPosition();

      final settings =
          verify(
                () => geo.getCurrentPosition(
                  locationSettings: captureAny(named: 'locationSettings'),
                ),
              ).captured.single
              as LocationSettings;
      expect(settings.accuracy, LocationAccuracy.low);
      expect(settings.timeLimit, GeolocatorLocationService.fixTimeLimit);
    });

    test('throws LocationServiceDisabledException when services are off, '
        'without checking permission', () async {
      when(() => geo.isLocationServiceEnabled()).thenAnswer((_) async => false);

      await expectLater(
        service.getCurrentPosition(),
        throwsA(isA<LocationServiceDisabledException>()),
      );
      verifyNever(() => geo.checkPermission());
    });

    test('throws LocationPermissionDeniedException without prompting when '
        'permission is denied', () async {
      when(() => geo.isLocationServiceEnabled()).thenAnswer((_) async => true);
      when(() => geo.checkPermission())
          .thenAnswer((_) async => LocationPermission.denied);

      await expectLater(
        service.getCurrentPosition(),
        throwsA(isA<LocationPermissionDeniedException>()),
      );
      verifyNever(() => geo.requestPermission());
    });

    test('throws LocationPermanentlyDeniedException when permission is '
        'denied forever', () async {
      when(() => geo.isLocationServiceEnabled()).thenAnswer((_) async => true);
      when(() => geo.checkPermission())
          .thenAnswer((_) async => LocationPermission.deniedForever);

      await expectLater(
        service.getCurrentPosition(),
        throwsA(isA<LocationPermanentlyDeniedException>()),
      );
    });

    test(
      'falls back to the last known position when the fix times out',
      () async {
        givenReady();
        givenFix(() async => throw TimeoutException('no fix'));
        when(() => geo.getLastKnownPosition())
            .thenAnswer((_) async => _position(19.07, 72.87));

        expect(
          await service.getCurrentPosition(),
          const Coordinates(lat: 19.07, lon: 72.87),
        );
      },
    );

    test('rethrows the timeout when there is no last known position', () async {
      givenReady();
      givenFix(() async => throw TimeoutException('no fix'));
      when(() => geo.getLastKnownPosition()).thenAnswer((_) async => null);

      await expectLater(
        service.getCurrentPosition(),
        throwsA(isA<TimeoutException>()),
      );
    });

    test("maps the plugin's service-disabled error when services go off "
        'during the fix', () async {
      givenReady();
      givenFix(
        () async => throw const geolocator.LocationServiceDisabledException(),
      );

      await expectLater(
        service.getCurrentPosition(),
        throwsA(isA<LocationServiceDisabledException>()),
      );
    });

    test("maps the plugin's permission error when access is revoked during "
        'the fix', () async {
      givenReady();
      givenFix(() async => throw const PermissionDeniedException('revoked'));

      await expectLater(
        service.getCurrentPosition(),
        throwsA(
          isA<LocationPermissionDeniedException>().having(
            (e) => e.message,
            'message',
            contains('revoked'),
          ),
        ),
      );
    });

    test('lets other plugin errors through', () async {
      givenReady();
      givenFix(() async => throw const PositionUpdateException('gps glitch'));

      await expectLater(
        service.getCurrentPosition(),
        throwsA(isA<PositionUpdateException>()),
      );
    });
  });

  group('settings shortcuts', () {
    test('openAppSettings opens the app page', () async {
      when(() => geo.openAppSettings()).thenAnswer((_) async => true);

      expect(await service.openAppSettings(), isTrue);
    });

    test('openLocationSettings opens location settings', () async {
      when(() => geo.openLocationSettings()).thenAnswer((_) async => false);

      expect(await service.openLocationSettings(), isFalse);
    });
  });
}
