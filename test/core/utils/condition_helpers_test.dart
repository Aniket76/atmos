import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:weather_app/app/theme/extensions/condition_tint.dart';
import 'package:weather_app/core/l10n/l10n.dart';
import 'package:weather_app/core/utils/compass_direction.dart';
import 'package:weather_app/core/utils/condition_label.dart';
import 'package:weather_app/core/utils/condition_tint_mapper.dart';

void main() {
  final en = lookupAppLocalizations(const Locale('en'));
  final hi = lookupAppLocalizations(const Locale('hi'));

  group('ConditionLabel', () {
    final cases = <int, String>{
      200: en.condThunderstorm,
      232: en.condThunderstorm,
      300: en.condDrizzle,
      321: en.condDrizzle,
      500: en.condRain,
      501: en.condRain,
      502: en.condHeavyRain,
      504: en.condHeavyRain,
      511: en.condRain,
      520: en.condRain,
      521: en.condRain,
      522: en.condHeavyRain,
      531: en.condHeavyRain,
      550: en.condRain,
      600: en.condSnow,
      622: en.condSnow,
      701: en.condMist,
      711: en.condSmoke,
      721: en.condHaze,
      731: en.condDust,
      741: en.condFog,
      751: en.condDust,
      761: en.condDust,
      762: en.condDust,
      771: en.condThunderstorm,
      781: en.condThunderstorm,
      800: en.condClear,
      801: en.condPartlyCloudy,
      802: en.condPartlyCloudy,
      803: en.condCloudy,
      804: en.condCloudy,
      999: en.condCloudy,
    };
    for (final MapEntry(key: code, value: label) in cases.entries) {
      test('labels $code as "$label"', () {
        expect(ConditionLabel.of(code, en), label);
      });
    }

    test('uses the Hindi strings under hi', () {
      expect(ConditionLabel.of(800, hi), hi.condClear);
    });
  });

  group('ConditionTintMapper', () {
    ConditionTintKey key(int code, {bool isDay = true}) =>
        ConditionTintMapper.keyFor(code: code, isDay: isDay);

    test('maps every group', () {
      expect(key(210), ConditionTintKey.thunder);
      expect(key(310), ConditionTintKey.drizzle);
      expect(key(501), ConditionTintKey.rain);
      expect(key(601), ConditionTintKey.snow);
      expect(key(741), ConditionTintKey.atmosphere);
      expect(key(803), ConditionTintKey.clouds);
    });

    test('separates clear day from clear night', () {
      expect(key(800), ConditionTintKey.clearDay);
      expect(key(800, isDay: false), ConditionTintKey.clearNight);
    });

    test('keeps partly cloudy at night as clouds', () {
      expect(key(802, isDay: false), ConditionTintKey.clouds);
    });

    test('falls back to clouds for an unknown code', () {
      expect(key(999), ConditionTintKey.clouds);
    });
  });

  group('CompassDirection.fromDegrees', () {
    final cases = <num, CompassDirection>{
      0: CompassDirection.n,
      22.4: CompassDirection.n,
      22.5: CompassDirection.ne,
      337.5: CompassDirection.n,
      359: CompassDirection.n,
      360: CompassDirection.n,
      315: CompassDirection.nw,
      180: CompassDirection.s,
      90: CompassDirection.e,
      135: CompassDirection.se,
      225: CompassDirection.sw,
      270: CompassDirection.w,
    };
    for (final MapEntry(key: deg, value: expected) in cases.entries) {
      test('$deg is ${expected.name}', () {
        expect(CompassDirection.fromDegrees(deg), expected);
      });
    }
  });
}
