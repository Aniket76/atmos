import 'package:injectable/injectable.dart';
import 'package:weather_app/core/error/result.dart';
import 'package:weather_app/core/location/coordinates.dart';
import 'package:weather_app/core/utils/clock.dart';
import 'package:weather_app/features/weather/domain/entities/weather_bundle.dart';
import 'package:weather_app/features/weather/domain/entities/weather_snapshot.dart';
import 'package:weather_app/features/weather/domain/repositories/weather_repository.dart';
import 'package:weather_app/features/weather/domain/usecases/aggregate_daily_forecast_use_case.dart';

/// Reads the cached weather for a place and shows it as of now (D1), marked
/// stale when it is older than ten minutes.
@injectable
class GetCachedWeather {
  /// Creates the use case.
  const new(this._repository, this._aggregate, this._clock);

  final WeatherRepository _repository;
  final AggregateDailyForecast _aggregate;
  final Clock _clock;

  /// The cached bundle for [coordinates], or `Success(null)` on a miss.
  Future<Result<WeatherBundle?>> call(Coordinates coordinates) async =>
      switch (await _repository.getCached(coordinates)) {
        Success(value: null) => const Result<WeatherBundle?>.success(null),
        Success(value: final WeatherSnapshot snapshot) =>
          Result<WeatherBundle?>.success(_assemble(snapshot)),
        Err(:final failure) => Result<WeatherBundle?>.err(failure),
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
