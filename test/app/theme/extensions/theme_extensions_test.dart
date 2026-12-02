import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:weather_app/app/theme/extensions/app_colors.dart';
import 'package:weather_app/app/theme/extensions/app_shadows.dart';
import 'package:weather_app/app/theme/extensions/aqi_colors.dart';
import 'package:weather_app/app/theme/extensions/condition_colors.dart';
import 'package:weather_app/app/theme/extensions/condition_tint.dart';
import 'package:weather_app/app/theme/tokens/app_palette.dart';

const _red = Color(0xFFFF0000);

List<Color> _appColorsValues(AppColors c) => [
  c.inkFaint,
  c.sun,
  c.rain,
  c.success,
  c.warning,
  c.offline,
  c.onOffline,
  c.devRibbon,
  c.onDevRibbon,
];

List<ConditionTint> _tints(ConditionColors c) => [
  for (final key in ConditionTintKey.values) c.of(key),
];

List<Color> _aqiValues(AqiColors c) => [
  for (var i = 1; i <= 5; i++) ...[c.backgroundFor(i), c.foregroundFor(i)],
];

void main() {
  group('AppColors', () {
    test('light and dark use the palette values', () {
      expect(AppColors.light.warning, AppPalette.warningLight);
      expect(AppColors.dark.warning, AppPalette.warningDark);
      expect(AppColors.light.rain, AppPalette.rainLight);
      expect(AppColors.dark.devRibbon, AppPalette.devRibbon);
    });

    test('copyWith with no arguments keeps every value', () {
      expect(
        _appColorsValues(AppColors.light.copyWith()),
        _appColorsValues(AppColors.light),
      );
    });

    test('copyWith replaces every given value', () {
      final copy = AppColors.light.copyWith(
        inkFaint: _red,
        sun: _red,
        rain: _red,
        success: _red,
        warning: _red,
        offline: _red,
        onOffline: _red,
        devRibbon: _red,
        onDevRibbon: _red,
      );
      expect(_appColorsValues(copy), everyElement(_red));
    });

    test('lerp goes from light at 0 to dark at 1', () {
      expect(
        _appColorsValues(AppColors.light.lerp(AppColors.dark, 0)),
        _appColorsValues(AppColors.light),
      );
      expect(
        _appColorsValues(AppColors.light.lerp(AppColors.dark, 1)),
        _appColorsValues(AppColors.dark),
      );
    });

    test('lerp with no other extension returns itself', () {
      expect(AppColors.light.lerp(null, 0.5), same(AppColors.light));
    });
  });

  group('ConditionTint', () {
    const tint = ConditionTint(container: _red, onContainer: Color(0xFF000000));

    test('muted on-container is on-container at 72 % alpha', () {
      expect(tint.onContainerMuted.a, closeTo(0.72, 0.001));
      expect(tint.onContainerMuted.r, tint.onContainer.r);
    });

    test('lerp interpolates both colours', () {
      const other = ConditionTint(
        container: Color(0xFF0000FF),
        onContainer: Color(0xFFFFFFFF),
      );
      expect(ConditionTint.lerp(tint, other, 0), tint);
      expect(ConditionTint.lerp(tint, other, 1), other);
    });

    test('equality and hashCode compare both colours', () {
      const same = ConditionTint(
        container: _red,
        onContainer: Color(0xFF000000),
      );
      expect(tint, same);
      expect(tint.hashCode, same.hashCode);
      expect(
        tint,
        isNot(const ConditionTint(container: _red, onContainer: _red)),
      );
    });
  });

  group('ConditionColors', () {
    test('of returns the tint for every key from the palette', () {
      const light = ConditionColors.light;
      expect(
        light.of(ConditionTintKey.clearDay).container,
        AppPalette.clearDayLight,
      );
      expect(
        ConditionColors.dark.of(ConditionTintKey.atmosphere).onContainer,
        AppPalette.onAtmosphereDark,
      );
      expect(_tints(light).toSet(), hasLength(ConditionTintKey.values.length));
    });

    test('copyWith with no arguments keeps every tint', () {
      expect(
        _tints(ConditionColors.light.copyWith()),
        _tints(ConditionColors.light),
      );
    });

    test('copyWith replaces every given tint', () {
      const red = ConditionTint(container: _red, onContainer: _red);
      final copy = ConditionColors.light.copyWith(
        clearDay: red,
        clearNight: red,
        clouds: red,
        rain: red,
        drizzle: red,
        thunder: red,
        snow: red,
        atmosphere: red,
      );
      expect(_tints(copy), everyElement(red));
    });

    test('lerp goes from light at 0 to dark at 1', () {
      expect(
        _tints(ConditionColors.light.lerp(ConditionColors.dark, 0)),
        _tints(ConditionColors.light),
      );
      expect(
        _tints(ConditionColors.light.lerp(ConditionColors.dark, 1)),
        _tints(ConditionColors.dark),
      );
    });

    test('lerp with no other extension returns itself', () {
      expect(
        ConditionColors.light.lerp(null, 0.5),
        same(ConditionColors.light),
      );
    });
  });

  group('AqiColors', () {
    test('maps AQI 1–5 to swatches with matching text colours', () {
      const aqi = AqiColors.light;
      expect(aqi.backgroundFor(1), AppPalette.aqi1Light);
      expect(aqi.backgroundFor(5), AppPalette.aqi5Light);
      for (var i = 1; i <= 4; i++) {
        expect(aqi.foregroundFor(i), AppPalette.onAqiLight);
      }
      expect(aqi.foregroundFor(5), AppPalette.onAqiDark);
      expect(AqiColors.dark.backgroundFor(3), AppPalette.aqi3Dark);
      expect(AqiColors.dark.foregroundFor(5), AppPalette.onAqiDark);
    });

    test('throws for an AQI outside 1–5', () {
      expect(() => AqiColors.light.backgroundFor(0), throwsArgumentError);
      expect(() => AqiColors.light.backgroundFor(6), throwsArgumentError);
      expect(() => AqiColors.light.foregroundFor(0), throwsArgumentError);
      expect(() => AqiColors.light.foregroundFor(6), throwsArgumentError);
    });

    test('copyWith with no arguments keeps every value', () {
      expect(
        _aqiValues(AqiColors.light.copyWith()),
        _aqiValues(AqiColors.light),
      );
    });

    test('copyWith replaces every given value', () {
      final copy = AqiColors.light.copyWith(
        good: _red,
        fair: _red,
        moderate: _red,
        poor: _red,
        veryPoor: _red,
        onGood: _red,
        onFair: _red,
        onModerate: _red,
        onPoor: _red,
        onVeryPoor: _red,
      );
      expect(_aqiValues(copy), everyElement(_red));
    });

    test('lerp goes from light at 0 to dark at 1', () {
      expect(
        _aqiValues(AqiColors.light.lerp(AqiColors.dark, 0)),
        _aqiValues(AqiColors.light),
      );
      expect(
        _aqiValues(AqiColors.light.lerp(AqiColors.dark, 1)),
        _aqiValues(AqiColors.dark),
      );
    });

    test('lerp with no other extension returns itself', () {
      expect(AqiColors.light.lerp(null, 0.5), same(AqiColors.light));
    });
  });

  group('AppShadows', () {
    test('float and sheet match DESIGN.md §3.7', () {
      final float = AppShadows.light.float.single;
      expect(float.offset, const Offset(0, 4));
      expect(float.blurRadius, 16);
      expect(float.color, AppPalette.shadowFloatLight);
      final sheet = AppShadows.dark.sheet.single;
      expect(sheet.offset, const Offset(0, -8));
      expect(sheet.blurRadius, 24);
      expect(sheet.color, AppPalette.shadowSheetDark);
    });

    test('copyWith keeps or replaces each list', () {
      const custom = [BoxShadow(color: _red)];
      final kept = AppShadows.light.copyWith();
      expect(kept.float, AppShadows.light.float);
      expect(kept.sheet, AppShadows.light.sheet);
      final replaced = AppShadows.light.copyWith(float: custom, sheet: custom);
      expect(replaced.float, custom);
      expect(replaced.sheet, custom);
    });

    test('lerp goes from light at 0 to dark at 1', () {
      expect(
        AppShadows.light.lerp(AppShadows.dark, 0).float,
        AppShadows.light.float,
      );
      expect(
        AppShadows.light.lerp(AppShadows.dark, 1).sheet,
        AppShadows.dark.sheet,
      );
    });

    test('lerp with no other extension returns itself', () {
      expect(AppShadows.light.lerp(null, 0.5), same(AppShadows.light));
    });
  });
}
