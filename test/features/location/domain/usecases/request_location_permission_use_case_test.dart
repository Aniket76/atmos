import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:weather_app/core/error/failures.dart';
import 'package:weather_app/core/error/result.dart';
import 'package:weather_app/core/location/location_permission_status.dart';
import 'package:weather_app/features/location/domain/repositories/location_repository.dart';
import 'package:weather_app/features/location/domain/usecases/request_location_permission_use_case.dart';

class _MockLocationRepository extends Mock implements LocationRepository;

void main() {
  late _MockLocationRepository repository;
  late RequestLocationPermission requestLocationPermission;

  setUp(() {
    repository = _MockLocationRepository();
    requestLocationPermission = RequestLocationPermission(repository);
  });

  void stubService(Result<bool> result) =>
      when(repository.isServiceEnabled).thenAnswer((_) async => result);

  void stubRequest(Result<LocationPermissionStatus> result) =>
      when(repository.requestPermission).thenAnswer((_) async => result);

  group('RequestLocationPermission', () {
    test('returns LocationServiceDisabledFailure without asking when location '
        'services are off', () async {
      stubService(const Result<bool>.success(false));

      expect(
        await requestLocationPermission(),
        const Result<void>.err(Failure.locationServiceDisabled()),
      );
      verifyNever(repository.requestPermission);
    });

    test('passes on the failure when the service check fails', () async {
      stubService(const Result<bool>.err(Failure.unknown()));

      expect(
        await requestLocationPermission(),
        const Result<void>.err(Failure.unknown()),
      );
      verifyNever(repository.requestPermission);
    });

    test('succeeds when permission is granted', () async {
      stubService(const Result<bool>.success(true));
      stubRequest(
        const Result<LocationPermissionStatus>.success(
          LocationPermissionStatus.granted,
        ),
      );

      expect(
        await requestLocationPermission(),
        const Result<void>.success(null),
      );
    });

    test(
      'returns LocationPermissionDeniedFailure when permission is denied',
      () async {
        stubService(const Result<bool>.success(true));
        stubRequest(
          const Result<LocationPermissionStatus>.success(
            LocationPermissionStatus.denied,
          ),
        );

        expect(
          await requestLocationPermission(),
          const Result<void>.err(Failure.locationPermissionDenied()),
        );
      },
    );

    test('returns LocationPermanentlyDeniedFailure when permission is denied '
        'forever', () async {
      stubService(const Result<bool>.success(true));
      stubRequest(
        const Result<LocationPermissionStatus>.success(
          LocationPermissionStatus.deniedForever,
        ),
      );

      expect(
        await requestLocationPermission(),
        const Result<void>.err(Failure.locationPermanentlyDenied()),
      );
    });

    test('passes on the failure when the permission request fails', () async {
      stubService(const Result<bool>.success(true));
      stubRequest(
        const Result<LocationPermissionStatus>.err(Failure.unknown()),
      );

      expect(
        await requestLocationPermission(),
        const Result<void>.err(Failure.unknown()),
      );
    });
  });
}
