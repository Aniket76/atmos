import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:weather_app/core/l10n/l10n.dart';
import 'package:weather_app/core/utils/unit_formatter.dart';
import 'package:weather_app/core/utils/units.dart';

void main() {
  const metric = UnitFormatter(units: Units.metric, locale: 'en');
  const imperial = UnitFormatter(units: Units.imperial, locale: 'en');
  final en = lookupAppLocalizations(const Locale('en'));

  group('temperature', () {
    test('converts and rounds', () {
      expect(metric.temperature(28), '28');
      expect(imperial.temperature(28), '82');
      expect(metric.temperature(30.5), '31');
    });

    test('shows -0 as 0 in both systems', () {
      expect(metric.temperature(-0.4), '0');
      expect(imperial.temperature(-17.9), '0');
    });

    test('keeps the sign of -0.6', () {
      expect(metric.temperature(-0.6), '-1');
    });

    test('labels', () {
      expect(metric.temperatureUnit(en), '°C');
      expect(imperial.temperatureUnit(en), '°F');
    });
  });

  test('wind converts m/s to km/h and mph', () {
    expect(metric.windSpeed(3.33), '12');
    expect(imperial.windSpeed(3.33), '7');
    expect(metric.windUnit(en), 'km/h');
    expect(imperial.windUnit(en), 'mph');
  });

  test('pressure is hPa or inHg', () {
    expect(metric.pressure(1012), '1,012');
    expect(imperial.pressure(1012), '29.88');
    expect(metric.pressureUnit(en), 'hPa');
    expect(imperial.pressureUnit(en), 'inHg');
  });

  test('visibility uses one decimal under 10', () {
    expect(metric.visibility(10000), '10');
    expect(imperial.visibility(10000), '6.2');
    expect(metric.visibility(6500), '6.5');
    expect(metric.visibility(20000), '20');
    expect(metric.visibilityUnit(en), 'km');
    expect(imperial.visibilityUnit(en), 'mi');
  });

  test('percent rounds and popPercent scales', () {
    expect(metric.percent(57.6), '58');
    expect(UnitFormatter.popPercent(0.2), 20);
  });
}
