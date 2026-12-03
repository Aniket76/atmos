import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:json_annotation/json_annotation.dart';
import 'package:weather_app/features/weather/data/models/air_pollution_dto.dart';
import 'package:weather_app/features/weather/data/models/current_weather_dto.dart';
import 'package:weather_app/features/weather/data/models/forecast_response_dto.dart';
import 'package:weather_app/features/weather/data/models/weather_city_dto.dart';
import 'package:weather_app/features/weather/data/models/weather_payload_dto.dart';

Map<String, Object?> fixture(String name) =>
    jsonDecode(File('test/fixtures/$name.json').readAsStringSync())
        as Map<String, Object?>;

void main() {
  group('CurrentWeatherDto', () {
    test('reads the current weather fixture', () {
      final dto = CurrentWeatherDto.fromJson(fixture('current_weather'));

      expect(dto.name, 'Pune');
      expect(dto.dt, 1764745200);
      expect(dto.timezone, 19800);
      expect(dto.visibility, 10000);
      expect(dto.main.temp, 28.4);
      expect(dto.main.feelsLike, 29.1);
      expect(dto.main.tempMin, 26);
      expect(dto.main.tempMax, 30.2);
      expect(dto.main.pressure, 1012);
      expect(dto.main.humidity, 58);
      expect(dto.wind.speed, 3.6);
      expect(dto.wind.deg, 300);
      expect(dto.clouds.all, 40);
      expect(dto.sys.sunrise, 1764723600);
      expect(dto.sys.sunset, 1764763800);
      expect(dto.weather.single.id, 802);
      expect(dto.weather.single.icon, '02d');
    });

    test('reads current weather without visibility or wind.deg', () {
      final dto = CurrentWeatherDto.fromJson(
        fixture('current_weather_missing_fields'),
      );

      expect(dto.visibility, isNull);
      expect(dto.wind.deg, isNull);
      expect(dto.wind.speed, 0);
    });

    test('throws CheckedFromJsonException for a missing required field', () {
      final json = fixture('current_weather')..remove('main');

      expect(
        () => CurrentWeatherDto.fromJson(json),
        throwsA(isA<CheckedFromJsonException>()),
      );
    });
  });

  group('ForecastResponseDto', () {
    test('reads the forecast fixture', () {
      final dto = ForecastResponseDto.fromJson(fixture('forecast'));

      expect(dto.items, hasLength(8));
      expect(dto.city.timezone, 19800);
      expect(dto.items.first.sys.pod, 'd');
      expect(dto.items[1].pop, 0.1);
      expect(dto.items.first.weather.single.id, 500);
    });

    test('reads a forecast item without pop', () {
      final dto = ForecastResponseDto.fromJson(fixture('forecast_missing_pop'));

      expect(dto.items.single.pop, isNull);
    });
  });

  group('AirPollutionDto', () {
    test('reads the air pollution fixture', () {
      final dto = AirPollutionDto.fromJson(fixture('air_pollution'));
      final item = dto.items.single;

      expect(item.main.aqi, 3);
      expect(item.components.pm25, 28.7);
      expect(item.components.pm10, 45.1);
      expect(item.components.o3, 60.5);
      expect(item.components.no2, 12.3);
      expect(item.components.so2, 5.2);
      expect(item.components.co, 320.4);
    });

    test('reads an empty air pollution list', () {
      expect(
        AirPollutionDto.fromJson(fixture('air_pollution_empty')).items,
        isEmpty,
      );
    });
  });

  group('WeatherPayloadDto', () {
    WeatherPayloadDto payload({required bool withAir}) => WeatherPayloadDto(
      current: CurrentWeatherDto.fromJson(fixture('current_weather')),
      forecast: ForecastResponseDto.fromJson(fixture('forecast')),
      air: withAir ? AirPollutionDto.fromJson(fixture('air_pollution')) : null,
    );

    for (final withAir in [true, false]) {
      test('round-trips through JSON (air quality: $withAir)', () {
        final dto = payload(withAir: withAir);

        final decoded = jsonDecode(jsonEncode(dto.toJson()));

        expect(
          WeatherPayloadDto.fromJson(decoded as Map<String, Object?>),
          dto,
        );
      });
    }
  });

  group('WeatherCityDto', () {
    for (final state in ['Maharashtra', null]) {
      test('round-trips with state $state', () {
        final dto = WeatherCityDto(
          name: 'Pune',
          country: 'IN',
          lat: 18.5204,
          lon: 73.8567,
          state: state,
        );

        final decoded = jsonDecode(jsonEncode(dto.toJson()));

        expect(WeatherCityDto.fromJson(decoded as Map<String, Object?>), dto);
      });
    }
  });
}
