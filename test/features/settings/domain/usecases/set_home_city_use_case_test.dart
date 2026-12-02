import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:weather_app/core/error/failures.dart';
import 'package:weather_app/core/error/result.dart';
import 'package:weather_app/features/location/domain/entities/city.dart';
import 'package:weather_app/features/settings/domain/repositories/settings_repository.dart';
import 'package:weather_app/features/settings/domain/usecases/set_home_city_use_case.dart';

class _MockSettingsRepository extends Mock implements SettingsRepository;

void main() {
  const pune = City(
    name: 'Pune',
    state: 'Maharashtra',
    country: 'IN',
    lat: 18.52,
    lon: 73.86,
  );

  late _MockSettingsRepository repository;
  late SetHomeCity setHomeCity;

  setUp(() {
    repository = _MockSettingsRepository();
    setHomeCity = SetHomeCity(repository);
  });

  group('SetHomeCity', () {
    test('saves the city it is given', () async {
      when(() => repository.setHomeCity(pune))
          .thenAnswer((_) async => const Result<void>.success(null));

      expect(await setHomeCity(pune), const Result<void>.success(null));
      verify(() => repository.setHomeCity(pune)).called(1);
    });

    test('returns the failure when the repository fails', () async {
      when(() => repository.setHomeCity(pune))
          .thenAnswer((_) async => const Result<void>.err(Failure.cache()));

      expect(await setHomeCity(pune), const Result<void>.err(Failure.cache()));
    });
  });
}
