import 'dart:io';

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:weather_app/core/utils/weather_icon_mapper.dart';
import 'package:weather_app/gen/assets.gen.dart';

void main() {
  final icons = Assets.icons.weather;

  void expectIcon(int code, SvgGenImage expected, {required bool isDay}) {
    expect(
      WeatherIconMapper.iconFor(code: code, isDay: isDay).path,
      expected.path,
      reason: 'code $code, isDay $isDay',
    );
  }

  void expectBothTimes(List<int> codes, SvgGenImage expected) {
    for (final code in codes) {
      expectIcon(code, expected, isDay: true);
      expectIcon(code, expected, isDay: false);
    }
  }

  group('WeatherIconMapper', () {
    test('maps 2xx to thunderstorm', () {
      expectBothTimes([200, 211, 232, 299], icons.thunderstorm);
    });

    test('maps 3xx to drizzle', () {
      expectBothTimes([300, 310, 321], icons.drizzle);
    });

    test('maps 5xx to rain', () {
      expectBothTimes([500, 502, 511, 531], icons.rain);
    });

    test('maps 6xx to snow', () {
      expectBothTimes([600, 611, 622], icons.snow);
    });

    test('maps 7xx (mist, haze, smoke, fog, dust) to mist', () {
      expectBothTimes([701, 711, 721, 741, 761, 781], icons.mist);
    });

    test('maps 800 to clear day or clear night', () {
      expectIcon(800, icons.clearDay, isDay: true);
      expectIcon(800, icons.clearNight, isDay: false);
    });

    test('maps 801–802 to partly cloudy day or night', () {
      for (final code in [801, 802]) {
        expectIcon(code, icons.partlyCloudyDay, isDay: true);
        expectIcon(code, icons.partlyCloudyNight, isDay: false);
      }
    });

    test('maps 803–804 to clouds, day and night', () {
      expectBothTimes([803, 804], icons.clouds);
    });

    test('falls back to clouds for codes OpenWeather does not define', () {
      expectBothTimes([-1, 0, 199, 400, 450, 805, 900, 999], icons.clouds);
    });
  });

  group('weather icon assets', () {
    test('every generated icon exists on disk', () {
      for (final icon in icons.values) {
        expect(File(icon.path).existsSync(), isTrue, reason: icon.path);
      }
    });

    testWidgets('every icon parses and renders with flutter_svg', (
      tester,
    ) async {
      await tester.pumpWidget(
        Directionality(
          textDirection: TextDirection.ltr,
          child: Wrap(
            children: [
              for (final icon in icons.values) icon.svg(width: 48, height: 48),
            ],
          ),
        ),
      );
      await tester.runAsync(() => Future<void>.delayed(Duration.zero));
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
    });
  });
}
