import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:weather_app/app/theme/extensions/condition_colors.dart';
import 'package:weather_app/app/theme/extensions/condition_tint.dart';
import 'package:weather_app/core/utils/unit_formatter.dart';
import 'package:weather_app/core/utils/units.dart';
import 'package:weather_app/features/weather/presentation/widgets/weather_hero_card.dart';

import '../../../../helpers/pump_app.dart';
import '../../../../helpers/weather_fixtures.dart';

void main() {
  const metric = UnitFormatter(units: Units.metric, locale: 'en');
  const imperial = UnitFormatter(units: Units.imperial, locale: 'en');
  final now = DateTime.utc(2026, 12, 3, 12);

  Future<void> pumpHero(
    WidgetTester tester, {
    int code = 802,
    bool isDay = true,
    UnitFormatter units = metric,
    bool stale = false,
    String cityName = 'Pune',
    double textScale = 1,
    Locale locale = const Locale('en'),
    bool disableAnimations = false,
    Size size = const Size(390, 844),
  }) async {
    tester.view
      ..physicalSize = size
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpApp(
      SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: WeatherHeroCard(
          city: pune.copyWith(name: cityName),
          current: currentWeather(code: code, isDay: isDay),
          highLow: (high: 31, low: 21),
          now: now,
          fetchedAt: now.subtract(const Duration(minutes: 25)),
          isStale: stale,
          units: units,
        ),
      ),
      textScale: textScale,
      locale: locale,
      disableAnimations: disableAnimations,
    );
  }

  Color? tintOf(WidgetTester tester) {
    final box = tester.widget<AnimatedContainer>(
      find.byType(AnimatedContainer),
    );
    return (box.decoration! as BoxDecoration).color;
  }

  testWidgets('uses the condition tint', (tester) async {
    await pumpHero(tester, code: 501);

    expect(tintOf(tester), ConditionColors.light.rain.container);
  });

  testWidgets('uses clearNight for clear at night', (tester) async {
    await pumpHero(tester, code: 800, isDay: false);

    expect(
      tintOf(tester),
      ConditionColors.light.of(ConditionTintKey.clearNight).container,
    );
  });

  testWidgets('shows the city, caption, temperature with °C, condition and '
      'feels-like line', (tester) async {
    await pumpHero(tester);

    expect(find.text('Pune'), findsOneWidget);
    expect(find.text('IN · Thu, Dec 3'), findsOneWidget);
    expect(find.textContaining('28', findRichText: true), findsWidgets);
    expect(find.text('°C', findRichText: true), findsOneWidget);
    expect(find.text('Partly cloudy'), findsOneWidget);
    expect(find.text('Feels like 29° · H 31° · L 21°'), findsOneWidget);
  });

  testWidgets('shows °F with imperial units', (tester) async {
    await pumpHero(tester, units: imperial);

    expect(find.text('°F', findRichText: true), findsOneWidget);
    expect(find.text('Feels like 84° · H 88° · L 70°'), findsOneWidget);
  });

  testWidgets('ellipsises a long city name after 2 lines', (tester) async {
    await pumpHero(tester, cityName: 'Llanfair ' * 20);

    final text = tester.widget<Text>(find.textContaining('Llanfair'));
    expect(text.maxLines, 2);
    expect(text.overflow, TextOverflow.ellipsis);
  });

  testWidgets('shows the stale pill only when stale', (tester) async {
    await pumpHero(tester);
    expect(find.text('Updated 25 min ago'), findsNothing);

    await pumpHero(tester, stale: true);
    expect(find.text('Updated 25 min ago'), findsOneWidget);
  });

  testWidgets('reads one merged label', (tester) async {
    final handle = tester.ensureSemantics();
    await pumpHero(tester);

    expect(
      find.bySemanticsLabel(
        'Pune, 28 degrees, partly cloudy, feels like 29, high 31, low 21',
      ),
      findsOneWidget,
    );
    handle.dispose();
  });

  testWidgets('moves the icon below the temperature at text scale 1.6', (
    tester,
  ) async {
    await pumpHero(tester, textScale: 1.6);

    final icon = tester.getRect(find.byType(SvgPicture));
    final temp = tester.getRect(find.byType(FittedBox).first);
    expect(icon.top, greaterThanOrEqualTo(temp.bottom));
  });

  for (final size in const [Size(390, 844), Size(320, 568)]) {
    testWidgets('does not overflow at text scale 2.0 on $size', (tester) async {
      await pumpHero(tester, textScale: 2, stale: true, size: size);

      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('animates the tint over the slow duration, or instantly with '
      'animations disabled', (tester) async {
    await pumpHero(tester);
    expect(
      tester.widget<AnimatedContainer>(find.byType(AnimatedContainer)).duration,
      const Duration(milliseconds: 360),
    );

    await pumpHero(tester, disableAnimations: true);
    expect(
      tester.widget<AnimatedContainer>(find.byType(AnimatedContainer)).duration,
      Duration.zero,
    );
  });

  testWidgets('uses Hindi copy under hi', (tester) async {
    await pumpHero(tester, locale: const Locale('hi'));

    expect(find.textContaining('अधिकतम'), findsOneWidget);
  });
}
