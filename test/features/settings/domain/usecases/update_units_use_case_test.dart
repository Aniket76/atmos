import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:weather_app/core/error/failures.dart';
import 'package:weather_app/core/error/result.dart';
import 'package:weather_app/core/utils/units.dart';
import 'package:weather_app/features/settings/domain/repositories/settings_repository.dart';
import 'package:weather_app/features/settings/domain/usecases/update_units_use_case.dart';

class _MockSettingsRepository extends Mock implements SettingsRepository;

void main() {
  late _MockSettingsRepository repository;
  late UpdateUnits updateUnits;

  setUp(() {
    repository = _MockSettingsRepository();
    updateUnits = UpdateUnits(repository);
  });

  group('UpdateUnits', () {
    test('saves Units.imperial through setUnits and returns Success', () async {
      when(() => repository.setUnits(Units.imperial))
          .thenAnswer((_) async => const Result<void>.success(null));

      expect(
        await updateUnits(Units.imperial),
        const Result<void>.success(null),
      );
      verify(() => repository.setUnits(Units.imperial)).called(1);
    });

    test('returns the failure when the repository fails', () async {
      when(() => repository.setUnits(Units.imperial))
          .thenAnswer((_) async => const Result<void>.err(Failure.cache()));

      expect(
        await updateUnits(Units.imperial),
        const Result<void>.err(Failure.cache()),
      );
    });
  });
}
