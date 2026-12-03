import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:weather_app/core/error/failures.dart';
import 'package:weather_app/core/error/result.dart';
import 'package:weather_app/core/location/coordinates.dart';
import 'package:weather_app/features/location/domain/entities/city.dart';
import 'package:weather_app/features/location/domain/repositories/geocoding_repository.dart';
import 'package:weather_app/features/location/domain/usecases/get_city_from_coordinates_use_case.dart';

import '../../../../helpers/weather_fixtures.dart';

class _MockGeocodingRepository extends Mock implements GeocodingRepository;

void main() {
  const coordinates = Coordinates(lat: 18.52, lon: 73.86);
  late _MockGeocodingRepository repository;
  late GetCityFromCoordinates useCase;

  setUp(() {
    repository = _MockGeocodingRepository();
    useCase = GetCityFromCoordinates(repository);
  });

  test('returns the city', () async {
    when(() => repository.cityAt(coordinates))
        .thenAnswer((_) async => const Result.success(pune));

    expect(await useCase(coordinates), const Result<City>.success(pune));
  });

  test('passes on the failure', () async {
    when(() => repository.cityAt(coordinates))
        .thenAnswer((_) async => const Result.err(Failure.notFound()));

    expect(
      await useCase(coordinates),
      const Result<City>.err(Failure.notFound()),
    );
  });
}
