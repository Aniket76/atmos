import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:weather_app/core/error/exceptions.dart';
import 'package:weather_app/core/error/failures.dart';
import 'package:weather_app/core/error/result.dart';
import 'package:weather_app/core/location/coordinates.dart';
import 'package:weather_app/core/location/location_permission_status.dart';
import 'package:weather_app/core/location/location_service.dart';
import 'package:weather_app/features/location/data/repositories/location_repository_impl.dart';

class _MockLocationService extends Mock implements LocationService;

void main() {
  late _MockLocationService service;
  late LocationRepositoryImpl repository;

  setUp(() {
    service = _MockLocationService();
    repository = LocationRepositoryImpl(service);
  });

  final pluginError = PlatformException(code: 'error', message: 'plugin');

  group('LocationRepositoryImpl', () {
    group('isServiceEnabled', () {
      test('returns Success with the service value', () async {
        when(service.isServiceEnabled).thenAnswer((_) async => true);

        expect(
          await repository.isServiceEnabled(),
          const Result<bool>.success(true),
        );
      });

      test(
        'maps a PlatformException from the plugin to UnknownFailure',
        () async {
          when(service.isServiceEnabled).thenThrow(pluginError);

          expect(
            await repository.isServiceEnabled(),
            const Result<bool>.err(Failure.unknown()),
          );
        },
      );
    });

    group('requestPermission', () {
      test('returns Success with the service value', () async {
        when(service.requestPermission)
            .thenAnswer((_) async => LocationPermissionStatus.deniedForever);

        expect(
          await repository.requestPermission(),
          const Result<LocationPermissionStatus>.success(
            LocationPermissionStatus.deniedForever,
          ),
        );
      });

      test('maps a thrown LocationServiceDisabledException to '
          'LocationServiceDisabledFailure', () async {
        when(service.requestPermission)
            .thenThrow(const LocationServiceDisabledException());

        expect(
          await repository.requestPermission(),
          const Result<LocationPermissionStatus>.err(
            Failure.locationServiceDisabled(),
          ),
        );
      });
    });

    group('openAppSettings', () {
      test('returns Success with the service value', () async {
        when(service.openAppSettings).thenAnswer((_) async => true);

        expect(
          await repository.openAppSettings(),
          const Result<bool>.success(true),
        );
      });

      test(
        'maps a PlatformException from the plugin to UnknownFailure',
        () async {
          when(service.openAppSettings).thenThrow(pluginError);

          expect(
            await repository.openAppSettings(),
            const Result<bool>.err(Failure.unknown()),
          );
        },
      );
    });

    group('openLocationSettings', () {
      test('returns Success with the service value', () async {
        when(service.openLocationSettings).thenAnswer((_) async => false);

        expect(
          await repository.openLocationSettings(),
          const Result<bool>.success(false),
        );
      });

      test(
        'maps a PlatformException from the plugin to UnknownFailure',
        () async {
          when(service.openLocationSettings).thenThrow(pluginError);

          expect(
            await repository.openLocationSettings(),
            const Result<bool>.err(Failure.unknown()),
          );
        },
      );
    });

    group('getCurrentPosition', () {
      const position = Coordinates(lat: 18.52, lon: 73.86);

      test('returns Success with the service position', () async {
        when(service.getCurrentPosition).thenAnswer((_) async => position);

        expect(
          await repository.getCurrentPosition(),
          const Result<Coordinates>.success(position),
        );
      });

      test('maps LocationServiceDisabledException to '
          'LocationServiceDisabledFailure', () async {
        when(service.getCurrentPosition)
            .thenThrow(const LocationServiceDisabledException());

        expect(
          await repository.getCurrentPosition(),
          const Result<Coordinates>.err(Failure.locationServiceDisabled()),
        );
      });

      test('maps a TimeoutException to UnknownFailure', () async {
        when(service.getCurrentPosition).thenThrow(TimeoutException('no fix'));

        expect(
          await repository.getCurrentPosition(),
          const Result<Coordinates>.err(Failure.unknown()),
        );
      });
    });
  });
}
