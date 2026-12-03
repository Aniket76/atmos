import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:weather_app/core/error/failures.dart';
import 'package:weather_app/core/error/result.dart';
import 'package:weather_app/core/location/coordinates.dart';
import 'package:weather_app/features/weather/domain/entities/weather_bundle.dart';
import 'package:weather_app/features/weather/domain/entities/weather_snapshot.dart';
import 'package:weather_app/features/weather/domain/repositories/weather_repository.dart';
import 'package:weather_app/features/weather/domain/usecases/aggregate_daily_forecast_use_case.dart';
import 'package:weather_app/features/weather/domain/usecases/get_cached_weather_use_case.dart';

import '../../../../helpers/fake_clock.dart';
import '../../../../helpers/weather_fixtures.dart';

class _MockWeatherRepository extends Mock implements WeatherRepository;

void main() {
  const coordinates = Coordinates(lat: 18.52, lon: 73.86);
  final fetchedAt = DateTime.utc(2026, 12, 3, 6);
  late _MockWeatherRepository repository;
  late FakeClock clock;
  late GetCachedWeather useCase;

  setUp(() {
    repository = _MockWeatherRepository();
    clock = FakeClock(fetchedAt);
    useCase = GetCachedWeather(
      repository,
      const AggregateDailyForecast(),
      clock,
    );
  });

  void answer(Result<WeatherSnapshot?> result) =>
      when(() => repository.getCached(coordinates))
          .thenAnswer((_) async => result);

  test('returns null when nothing is cached', () async {
    answer(const Result.success(null));

    expect(
      await useCase(coordinates),
      const Result<WeatherBundle?>.success(null),
    );
  });

  test('assembles the cached snapshot against the clock', () async {
    answer(
      Result.success(
        snapshot(
          fetchedAt: fetchedAt,
          forecast: [slot(DateTime.utc(2026, 12, 3, 9), temp: 25)],
        ),
      ),
    );
    clock.time = fetchedAt.add(const Duration(minutes: 11));

    final result = await useCase(coordinates);

    final bundle = (result as Success<WeatherBundle?>).value!;
    expect(bundle.isStale, isTrue);
    expect(bundle.fetchedAt, fetchedAt);
    expect(bundle.daily.single.isToday, isTrue);
    expect(bundle.hourly, hasLength(1));
  });

  test('passes on the failure', () async {
    answer(const Result.err(Failure.cache()));

    expect(
      await useCase(coordinates),
      const Result<WeatherBundle?>.err(Failure.cache()),
    );
  });
}
