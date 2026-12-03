import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:weather_app/core/error/failures.dart';
import 'package:weather_app/core/error/result.dart';
import 'package:weather_app/core/location/coordinates.dart';
import 'package:weather_app/features/location/domain/entities/city.dart';
import 'package:weather_app/features/location/domain/usecases/get_current_position_use_case.dart';
import 'package:weather_app/features/settings/domain/usecases/get_home_city_use_case.dart';
import 'package:weather_app/features/weather/domain/entities/location_source.dart';
import 'package:weather_app/features/weather/domain/usecases/resolve_weather_location_use_case.dart';

import '../../../../helpers/weather_fixtures.dart';

class _MockGetCurrentPosition extends Mock implements GetCurrentPosition;

class _MockGetHomeCity extends Mock implements GetHomeCity;

void main() {
  const position = Coordinates(lat: 18.52, lon: 73.86);
  late _MockGetCurrentPosition getCurrentPosition;
  late _MockGetHomeCity getHomeCity;
  late ResolveWeatherLocation useCase;

  setUp(() {
    getCurrentPosition = _MockGetCurrentPosition();
    getHomeCity = _MockGetHomeCity();
    useCase = ResolveWeatherLocation(getCurrentPosition, getHomeCity);
  });

  void gps(Result<Coordinates> result) =>
      when(getCurrentPosition.call).thenAnswer((_) async => result);
  void home(Result<City?> result) =>
      when(getHomeCity.call).thenAnswer((_) async => result);

  test('returns the device position when GPS works, without reading the '
      'home city', () async {
    gps(const Result.success(position));

    expect(await useCase(), const LocationSource.device(position));
    verifyNever(getHomeCity.call);
  });

  for (final failure in const [
    Failure.locationPermissionDenied(),
    Failure.locationPermanentlyDenied(),
    Failure.locationServiceDisabled(),
    Failure.unknown(),
  ]) {
    test('falls back to the home city when GPS fails with $failure', () async {
      gps(Result.err(failure));
      home(const Result.success(pune));

      expect(await useCase(), const LocationSource.homeCity(pune));
    });
  }

  test('returns none when GPS fails and no home city is saved', () async {
    gps(const Result.err(Failure.locationPermissionDenied()));
    home(const Result.success(null));

    expect(await useCase(), const LocationSource.none());
  });

  test('returns none when the home city cannot be read', () async {
    gps(const Result.err(Failure.locationPermissionDenied()));
    home(const Result.err(Failure.cache()));

    expect(await useCase(), const LocationSource.none());
  });
}
