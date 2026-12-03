import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:weather_app/core/error/exceptions.dart';
import 'package:weather_app/features/weather/data/mappers/weather_city_mapper.dart';
import 'package:weather_app/features/weather/data/mappers/weather_mapper.dart';
import 'package:weather_app/features/weather/data/models/air_pollution_dto.dart';
import 'package:weather_app/features/weather/data/models/condition_dto.dart';
import 'package:weather_app/features/weather/data/models/current_weather_dto.dart';
import 'package:weather_app/features/weather/data/models/forecast_response_dto.dart';
import 'package:weather_app/features/weather/data/models/weather_city_dto.dart';
import 'package:weather_app/features/weather/data/models/weather_payload_dto.dart';
import 'package:weather_app/features/weather/domain/entities/condition_group.dart';

import '../../../../helpers/weather_fixtures.dart';

Map<String, Object?> fixture(String name) =>
    jsonDecode(File('test/fixtures/$name.json').readAsStringSync())
        as Map<String, Object?>;

void main() {
  CurrentWeatherDto current([String name = 'current_weather']) =>
      CurrentWeatherDto.fromJson(fixture(name));

  group('CurrentWeatherDto.toEntity', () {
    test('converts unix seconds to UTC', () {
      final e = current().toEntity();

      expect(e.sunrise, DateTime.utc(2025, 12, 3, 1));
      expect(e.sunrise.isUtc, isTrue);
      expect(e.sunset, DateTime.utc(2025, 12, 3, 12, 10));
    });

    test('turns the timezone into a Duration', () {
      expect(
        current().toEntity().timezoneOffset,
        const Duration(hours: 5, minutes: 30),
      );
      final json = fixture('current_weather')..['timezone'] = -28800;
      expect(
        CurrentWeatherDto.fromJson(json).toEntity().timezoneOffset,
        const Duration(hours: -8),
      );
    });

    test('reads day from a d icon and night from an n icon', () {
      expect(current().toEntity().condition.isDay, isTrue);
      expect(
        current('current_weather_missing_fields').toEntity().condition,
        condition(800, isDay: false),
      );
    });

    test('maps the fields', () {
      final e = current().toEntity();

      expect(e.temp, 28.4);
      expect(e.feelsLike, 29.1);
      expect(e.windDeg, 300);
      expect(e.condition.group, ConditionGroup.clouds);
      expect(e.visibility, 10000);
    });

    test('defaults wind.deg to 0 and keeps a missing visibility null', () {
      final e = current('current_weather_missing_fields').toEntity();

      expect(e.windDeg, 0);
      expect(e.visibility, isNull);
    });

    test('throws ServerException for an empty weather list', () {
      final dto = current().copyWith(weather: const <ConditionDto>[]);

      expect(dto.toEntity, throwsA(isA<ServerException>()));
    });
  });

  group('ForecastItemDto.toEntity', () {
    final forecast = ForecastResponseDto.fromJson(fixture('forecast'));

    test('reads day and night from sys.pod', () {
      final slots = forecast.items.map((i) => i.toEntity()).toList();

      expect(slots.first.condition.isDay, isTrue);
      expect(slots[3].condition.isDay, isFalse);
    });

    test('converts the time and reads the fields', () {
      final slot = forecast.items[1].toEntity();

      expect(slot.time, DateTime.utc(2025, 12, 3, 10));
      expect(slot.pop, 0.1);
      expect(slot.condition.code, 801);
    });

    test('defaults pop to 0', () {
      final item = ForecastResponseDto.fromJson(fixture('forecast_missing_pop'))
          .items
          .single;

      expect(item.toEntity().pop, 0);
    });

    test('throws ServerException for an empty weather list', () {
      final item = forecast.items.first.copyWith(
        weather: const <ConditionDto>[],
      );

      expect(item.toEntity, throwsA(isA<ServerException>()));
    });
  });

  group('AirPollutionDto.toEntity', () {
    AirPollutionDto air(int aqi) {
      final json = fixture('air_pollution');
      ((((json['list']! as List).first as Map)['main']) as Map)['aqi'] = aqi;
      return AirPollutionDto.fromJson(json);
    }

    test('maps the components', () {
      final e = air(3).toEntity()!;

      expect(e.aqi, 3);
      expect(e.pm25, 28.7);
      expect(e.co, 320.4);
    });

    test('clamps AQI 0 to 1 and 7 to 5', () {
      expect(air(0).toEntity()!.aqi, 1);
      expect(air(7).toEntity()!.aqi, 5);
    });

    test('returns null air quality for an empty list', () {
      expect(
        AirPollutionDto.fromJson(fixture('air_pollution_empty')).toEntity(),
        isNull,
      );
    });
  });

  test('builds a snapshot with the given city and fetchedAt', () {
    final payload = WeatherPayloadDto(
      current: current(),
      forecast: ForecastResponseDto.fromJson(fixture('forecast')),
      air: AirPollutionDto.fromJson(fixture('air_pollution')),
    );
    final at = DateTime.utc(2026, 12, 3, 6);

    final snapshot = payload.toSnapshot(city: pune, fetchedAt: at);

    expect(snapshot.city, pune);
    expect(snapshot.fetchedAt, at);
    expect(snapshot.forecast, hasLength(8));
    expect(snapshot.airQuality, isNotNull);
  });

  group('city mapper', () {
    test('round-trips a city with a state', () {
      expect(pune.toWeatherCityDto().toEntity(), pune);
    });

    test('round-trips a city without a state', () {
      final city = pune.copyWith(state: null);

      expect(city.toWeatherCityDto().toEntity(), city);
      expect(
        city.toWeatherCityDto(),
        const WeatherCityDto(
          name: 'Pune',
          country: 'IN',
          lat: 18.5204,
          lon: 73.8567,
        ),
      );
    });
  });
}
