import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:weather_app/features/settings/data/models/home_city_dto.dart';

void main() {
  late Map<String, Object?> fixture;

  setUp(() {
    fixture = jsonDecode(
      File('test/fixtures/home_city.json').readAsStringSync(),
    ) as Map<String, Object?>;
  });

  group('HomeCityDto', () {
    test('reads the stored home-city JSON', () {
      expect(
        HomeCityDto.fromJson(fixture),
        const HomeCityDto(
          name: 'Pune',
          state: 'Maharashtra',
          country: 'IN',
          lat: 18.52,
          lon: 73.86,
        ),
      );
    });

    test('writes the same JSON it reads', () {
      expect(HomeCityDto.fromJson(fixture).toJson(), fixture);
    });

    test('round-trips a city without a state', () {
      const dto = HomeCityDto(
        name: 'Pune',
        country: 'IN',
        lat: 18.52,
        lon: 73.86,
      );

      final roundTripped = HomeCityDto.fromJson(
        jsonDecode(jsonEncode(dto.toJson())) as Map<String, Object?>,
      );

      expect(roundTripped, dto);
      expect(roundTripped.state, isNull);
    });
  });
}
