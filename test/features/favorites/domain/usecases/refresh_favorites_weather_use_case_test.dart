import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:weather_app/core/error/failures.dart';
import 'package:weather_app/core/error/result.dart';
import 'package:weather_app/features/favorites/domain/usecases/refresh_favorites_weather_use_case.dart';
import 'package:weather_app/features/weather/domain/entities/weather_bundle.dart';
import 'package:weather_app/features/weather/domain/usecases/fetch_weather_use_case.dart';

import '../../../../helpers/favorites_fixtures.dart';
import '../../../../helpers/search_fixtures.dart';
import '../../../../helpers/weather_fixtures.dart';

class _MockFetchWeather extends Mock implements FetchWeather;

void main() {
  late _MockFetchWeather fetchWeather;
  late RefreshFavoritesWeather useCase;

  setUpAll(() => registerFallbackValue(pune));

  setUp(() {
    fetchWeather = _MockFetchWeather();
    useCase = RefreshFavoritesWeather(fetchWeather);
  });

  test('returns an empty map and fetches nothing for no cities', () async {
    expect(await useCase(const []), isEmpty);
    verifyNever(() => fetchWeather(any()));
  });

  test('returns one result per city in input order', () async {
    when(() => fetchWeather(any()))
        .thenAnswer((_) async => Result<WeatherBundle>.success(bundle()));

    final result = await useCase([pune, mumbai, london]);

    expect(result.keys, [pune, mumbai, london]);
  });

  test('keeps successes and failures side by side', () async {
    when(() => fetchWeather(pune))
        .thenAnswer((_) async => Result<WeatherBundle>.success(bundle()));
    when(() => fetchWeather(mumbai)).thenAnswer(
      (_) async => const Result<WeatherBundle>.err(NetworkFailure()),
    );
    when(
      () => fetchWeather(london),
    ).thenAnswer((_) async => const Result<WeatherBundle>.err(ServerFailure()));

    final result = await useCase([pune, mumbai, london]);

    expect(result[pune], isA<Success<WeatherBundle>>());
    expect(result[mumbai], const Result<WeatherBundle>.err(NetworkFailure()));
    expect(result[london], const Result<WeatherBundle>.err(ServerFailure()));
  });

  test('starts every fetch before the first one completes', () async {
    final completers = {
      for (final c in [pune, mumbai, london])
        c: Completer<Result<WeatherBundle>>(),
    };
    for (final MapEntry(:key, :value) in completers.entries) {
      when(() => fetchWeather(key)).thenAnswer((_) => value.future);
    }

    final future = useCase([pune, mumbai, london]);

    for (final c in completers.keys) {
      verify(() => fetchWeather(c)).called(1);
    }
    for (final c in completers.values.toList().reversed) {
      c.complete(Result<WeatherBundle>.success(bundle()));
    }
    expect((await future).length, 3);
  });

  test('fetches a duplicated city once', () async {
    when(() => fetchWeather(any()))
        .thenAnswer((_) async => Result<WeatherBundle>.success(bundle()));

    final result = await useCase([pune, pune]);

    expect(result.length, 1);
    verify(() => fetchWeather(pune)).called(1);
  });
}
