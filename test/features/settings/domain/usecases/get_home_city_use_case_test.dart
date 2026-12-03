import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:weather_app/core/error/failures.dart';
import 'package:weather_app/core/error/result.dart';
import 'package:weather_app/features/location/domain/entities/city.dart';
import 'package:weather_app/features/settings/domain/repositories/settings_repository.dart';
import 'package:weather_app/features/settings/domain/usecases/get_home_city_use_case.dart';

import '../../../../helpers/weather_fixtures.dart';

class _MockSettingsRepository extends Mock implements SettingsRepository;

void main() {
  late _MockSettingsRepository repository;
  late GetHomeCity useCase;

  setUp(() {
    repository = _MockSettingsRepository();
    useCase = GetHomeCity(repository);
  });

  test('returns the saved city', () async {
    when(repository.getHomeCity)
        .thenAnswer((_) async => const Result.success(pune));

    expect(await useCase(), const Result<City?>.success(pune));
  });

  test('returns null when none is saved', () async {
    when(repository.getHomeCity)
        .thenAnswer((_) async => const Result.success(null));

    expect(await useCase(), const Result<City?>.success(null));
  });

  test('passes on the failure', () async {
    when(repository.getHomeCity)
        .thenAnswer((_) async => const Result.err(Failure.cache()));

    expect(await useCase(), const Result<City?>.err(Failure.cache()));
  });
}
