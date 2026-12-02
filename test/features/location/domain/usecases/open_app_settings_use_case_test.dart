import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:weather_app/core/error/failures.dart';
import 'package:weather_app/core/error/result.dart';
import 'package:weather_app/features/location/domain/repositories/location_repository.dart';
import 'package:weather_app/features/location/domain/usecases/open_app_settings_use_case.dart';

class _MockLocationRepository extends Mock implements LocationRepository;

void main() {
  late _MockLocationRepository repository;
  late OpenAppSettings useCase;

  setUp(() {
    repository = _MockLocationRepository();
    useCase = OpenAppSettings(repository);
  });

  group('OpenAppSettings', () {
    test('returns true when the settings opened', () async {
      when(repository.openAppSettings)
          .thenAnswer((_) async => const Result<bool>.success(true));

      expect(await useCase(), const Result<bool>.success(true));
      verify(repository.openAppSettings).called(1);
    });

    test('returns false when they did not open', () async {
      when(repository.openAppSettings)
          .thenAnswer((_) async => const Result<bool>.success(false));

      expect(await useCase(), const Result<bool>.success(false));
    });

    test('passes on the failure', () async {
      when(repository.openAppSettings)
          .thenAnswer((_) async => const Result<bool>.err(Failure.unknown()));

      expect(await useCase(), const Result<bool>.err(Failure.unknown()));
    });
  });
}
