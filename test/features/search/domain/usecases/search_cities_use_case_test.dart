import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:weather_app/core/error/failures.dart';
import 'package:weather_app/core/error/result.dart';
import 'package:weather_app/features/location/domain/entities/city.dart';
import 'package:weather_app/features/location/domain/repositories/geocoding_repository.dart';
import 'package:weather_app/features/search/domain/usecases/search_cities_use_case.dart';

import '../../../../helpers/search_fixtures.dart';

class _MockGeocodingRepository extends Mock implements GeocodingRepository;

void main() {
  late _MockGeocodingRepository repository;
  late SearchCities useCase;

  setUp(() {
    repository = _MockGeocodingRepository();
    useCase = SearchCities(repository);
  });

  for (final blank in ['', '   ']) {
    test(
      'returns Success([]) without calling the repository for "$blank"',
      () async {
        expect(await useCase(blank), const Result<List<City>>.success([]));
        verifyNever(() => repository.search(any()));
      },
    );
  }

  test('trims the query before searching', () async {
    when(() => repository.search('Pune'))
        .thenAnswer((_) async => const Result<List<City>>.success([]));

    await useCase('  Pune ');

    verify(() => repository.search('Pune')).called(1);
  });

  test('passes the cities through in order', () async {
    when(() => repository.search('London')).thenAnswer(
      (_) async => const Result<List<City>>.success([london, londonOntario]),
    );

    expect(
      await useCase('London'),
      const Result<List<City>>.success([london, londonOntario]),
    );
  });

  for (final failure in <Failure>[
    const Failure.network(),
    const Failure.unauthorized(),
    const Failure.rateLimit(),
    const Failure.server(statusCode: 500),
    const Failure.notFound(),
    const Failure.unknown(),
  ]) {
    test('passes $failure through', () async {
      when(() => repository.search(any()))
          .thenAnswer((_) async => Result<List<City>>.err(failure));

      expect(await useCase('x'), Result<List<City>>.err(failure));
    });
  }
}
