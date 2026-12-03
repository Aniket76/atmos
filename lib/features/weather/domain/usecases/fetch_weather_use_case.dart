import 'package:injectable/injectable.dart';
import 'package:weather_app/core/error/result.dart';
import 'package:weather_app/core/utils/clock.dart';
import 'package:weather_app/features/location/domain/entities/city.dart';
import 'package:weather_app/features/weather/domain/entities/weather_bundle.dart';
import 'package:weather_app/features/weather/domain/entities/weather_snapshot.dart';
import 'package:weather_app/features/weather/domain/repositories/weather_repository.dart';
import 'package:weather_app/features/weather/domain/usecases/aggregate_daily_forecast_use_case.dart';

/// Fetches fresh weather for a city from the network and builds the bundle.
@injectable
class FetchWeather {
  /// Creates the use case.
  const new(this._repository, this._aggregate, this._clock);

  final WeatherRepository _repository;
  final AggregateDailyForecast _aggregate;
  final Clock _clock;

  /// The fresh bundle for [city].
  Future<Result<WeatherBundle>> call(City city) async =>
      switch (await _repository.fetch(city)) {
        Success(value: final WeatherSnapshot snapshot) =>
          Result<WeatherBundle>.success(_assemble(snapshot)),
        Err(:final failure) => Result<WeatherBundle>.err(failure),
      };

  WeatherBundle _assemble(WeatherSnapshot s) {
    final now = _clock.now();
    return WeatherBundle.assemble(
      s,
      now: now,
      daily: _aggregate(
        s.forecast,
        utcOffset: s.current.timezoneOffset,
        now: now,
        currentTemp: s.current.temp,
      ),
    );
  }
}
