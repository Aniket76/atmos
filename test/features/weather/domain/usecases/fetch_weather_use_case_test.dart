import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:weather_app/core/error/failures.dart';
import 'package:weather_app/core/error/result.dart';
import 'package:weather_app/features/weather/domain/entities/weather_bundle.dart';
import 'package:weather_app/features/weather/domain/entities/weather_snapshot.dart';
import 'package:weather_app/features/weather/domain/repositories/weather_repository.dart';
import 'package:weather_app/features/weather/domain/usecases/aggregate_daily_forecast_use_case.dart';
import 'package:weather_app/features/weather/domain/usecases/fetch_weather_use_case.dart';

import '../../../../helpers/fake_clock.dart';
import '../../../../helpers/weather_fixtures.dart';

class _MockWeatherRepository extends Mock implements WeatherRepository;

void main() {
  final now = DateTime.utc(2026, 12, 3, 6);
  late _MockWeatherRepository repository;
  late FetchWeather useCase;

  setUp(() {
    repository = _MockWeatherRepository();
    useCase = FetchWeather(
      repository,
      const AggregateDailyForecast(),
      FakeClock(now),
    );
  });

  test('assembles the fetched snapshot as fresh', () async {
    when(() => repository.fetch(pune)).thenAnswer(
      (_) async => Result<WeatherSnapshot>.success(
        snapshot(
          fetchedAt: now,
          forecast: [slot(DateTime.utc(2026, 12, 4, 9))],
        ),
      ),
    );

    final bundle = (await useCase(pune) as Success<WeatherBundle>).value;

    expect(bundle.isStale, isFalse);
    expect(bundle.city, pune);
    expect(bundle.daily.map((d) => d.isToday), [false]);
  });

  test('passes on the failure', () async {
    when(() => repository.fetch(pune)).thenAnswer(
      (_) async => const Result<WeatherSnapshot>.err(Failure.network()),
    );

    expect(
      await useCase(pune),
      const Result<WeatherBundle>.err(Failure.network()),
    );
  });
}
