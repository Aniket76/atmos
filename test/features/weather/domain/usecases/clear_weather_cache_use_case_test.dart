import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:weather_app/core/error/failures.dart';
import 'package:weather_app/core/error/result.dart';
import 'package:weather_app/features/weather/domain/repositories/weather_repository.dart';
import 'package:weather_app/features/weather/domain/usecases/clear_weather_cache_use_case.dart';

class _MockWeatherRepository extends Mock implements WeatherRepository;

void main() {
  late _MockWeatherRepository repository;
  late ClearWeatherCache clearWeatherCache;

  setUp(() {
    repository = _MockWeatherRepository();
    clearWeatherCache = ClearWeatherCache(repository);
  });

  group('ClearWeatherCache', () {
    test('clears through the repository and returns Success', () async {
      when(repository.clearCache)
          .thenAnswer((_) async => const Result<void>.success(null));

      expect(await clearWeatherCache(), const Result<void>.success(null));
      verify(repository.clearCache).called(1);
    });

    test('returns the failure when the repository fails', () async {
      when(repository.clearCache)
          .thenAnswer((_) async => const Result<void>.err(Failure.cache()));

      expect(
        await clearWeatherCache(),
        const Result<void>.err(Failure.cache()),
      );
    });
  });
}
