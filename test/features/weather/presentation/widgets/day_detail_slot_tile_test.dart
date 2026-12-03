import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:weather_app/app/theme/extensions/app_colors.dart';
import 'package:weather_app/core/utils/unit_formatter.dart';
import 'package:weather_app/core/utils/units.dart';
import 'package:weather_app/features/weather/presentation/widgets/day_detail_slot_tile.dart';

import '../../../../helpers/pump_app.dart';
import '../../../../helpers/weather_fixtures.dart';

void main() {
  const metric = UnitFormatter(units: Units.metric, locale: 'en');
  const imperial = UnitFormatter(units: Units.imperial, locale: 'en');
  const metricHi = UnitFormatter(units: Units.metric, locale: 'hi');
  const ist = Duration(hours: 5, minutes: 30);
  // 12:30 UTC is 18:00 in +05:30. 10 / 3 m/s is 12 km/h and 7 mph.
  final noon = DateTime.utc(2026, 12, 1, 12, 30);

  Future<void> pumpTile(
    WidgetTester tester, {
    DateTime? time,
    Duration offset = ist,
    double pop = 0.2,
    bool isDay = true,
    int code = 802,
    UnitFormatter units = metric,
    bool singleLine = false,
    Locale locale = const Locale('en'),
    double textScale = 1,
  }) => tester.pumpApp(
    DayDetailSlotTile(
      slot: slot(
        time ?? noon,
        temp: 27,
        code: code,
        pop: pop,
        isDay: isDay,
        windSpeed: 10 / 3,
        humidity: 60,
      ),
      utcOffset: offset,
      units: units,
      singleLine: singleLine,
    ),
    locale: locale,
    textScale: textScale,
  );

  void useSmallScreen(WidgetTester tester) {
    tester.view.physicalSize = const Size(320, 568);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
  }

  String assetName(WidgetTester tester) =>
      (tester.widget<SvgPicture>(find.byType(SvgPicture)).bytesLoader
              as SvgAssetLoader)
          .assetName;

  testWidgets('shows the slot time in the city time for a +05:30 offset', (
    tester,
  ) async {
    await pumpTile(tester, time: DateTime.utc(2026, 12, 1, 0, 30));

    expect(find.text('06:00'), findsOneWidget);
  });

  testWidgets('shows the slot time in the city time for a -03:00 offset', (
    tester,
  ) async {
    await pumpTile(
      tester,
      time: DateTime.utc(2026, 12, 1, 3),
      offset: const Duration(hours: -3),
    );

    expect(find.text('00:00'), findsOneWidget);
  });

  testWidgets('draws the night icon for a night slot', (tester) async {
    await pumpTile(tester, code: 800);
    final day = assetName(tester);
    await pumpTile(tester, code: 800, isDay: false);

    expect(assetName(tester), isNot(day));
    expect(assetName(tester), contains('night'));
  });

  testWidgets('shows the condition label', (tester) async {
    await pumpTile(tester);

    expect(find.text('Partly cloudy'), findsOneWidget);
  });

  testWidgets('shows the temperature in metric and imperial', (tester) async {
    await pumpTile(tester);
    expect(find.text('27°'), findsOneWidget);

    await pumpTile(tester, units: imperial);
    expect(find.text('81°'), findsOneWidget);
  });

  testWidgets('always shows the rain chip in the rain colour', (tester) async {
    for (final (pop, label) in [(0.0, '0%'), (0.2, '20%'), (1.0, '100%')]) {
      await pumpTile(tester, pop: pop);

      expect(
        tester.widget<Text>(find.text(label)).style?.color,
        AppColors.light.rain,
      );
      final icon = tester.widget<Icon>(find.byIcon(Icons.water_drop_rounded));
      expect(icon.color, AppColors.light.rain);
    }
  });

  testWidgets('shows the wind with its unit', (tester) async {
    await pumpTile(tester);
    expect(find.text('12 km/h'), findsOneWidget);

    await pumpTile(tester, units: imperial);
    expect(find.text('7 mph'), findsOneWidget);
  });

  testWidgets('shows the humidity', (tester) async {
    await pumpTile(tester);

    expect(find.text('60%'), findsOneWidget);
  });

  testWidgets('puts everything in one row when singleLine is true', (
    tester,
  ) async {
    await pumpTile(tester, singleLine: true);

    expect(find.byType(Wrap), findsNothing);
    final y = tester.getCenter(find.text('18:00')).dy;
    for (final finder in [
      find.text('Partly cloudy'),
      find.text('20%'),
      find.text('12 km/h'),
      find.text('60%'),
      find.text('27°'),
    ]) {
      expect(tester.getCenter(finder).dy, closeTo(y, 1));
    }
  });

  testWidgets('uses two lines with a Wrap of chips when singleLine is false', (
    tester,
  ) async {
    await pumpTile(tester);

    final wrap = find.byType(Wrap);
    expect(wrap, findsOneWidget);
    for (final icon in [
      Icons.water_drop_rounded,
      Icons.air_rounded,
      Icons.water_rounded,
    ]) {
      expect(
        find.descendant(of: wrap, matching: find.byIcon(icon)),
        findsOneWidget,
      );
    }
    expect(
      tester.getTopLeft(wrap).dy,
      greaterThanOrEqualTo(tester.getBottomLeft(find.text('27°')).dy),
    );
    // The chips start under the icon.
    expect(
      tester.getTopLeft(wrap).dx,
      tester.getTopLeft(find.byType(SvgPicture)).dx,
    );
  });

  testWidgets('exposes one merged label, metric and imperial, en and hi', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();

    await pumpTile(tester);
    expect(
      find.bySemanticsLabel(
        '18:00, 27 degrees, partly cloudy, 20 percent chance of rain, '
        'wind 12 kilometres per hour, humidity 60 percent',
      ),
      findsOneWidget,
    );
    expect(find.bySemanticsLabel('27°'), findsNothing);

    await pumpTile(tester, units: imperial);
    expect(
      find.bySemanticsLabel(
        '18:00, 81 degrees, partly cloudy, 20 percent chance of rain, '
        'wind 7 miles per hour, humidity 60 percent',
      ),
      findsOneWidget,
    );

    await pumpTile(tester, pop: 0);
    expect(
      find.bySemanticsLabel(RegExp('0 percent chance of rain')),
      findsOneWidget,
    );

    await pumpTile(tester, units: metricHi, locale: const Locale('hi'));
    expect(
      find.bySemanticsLabel(RegExp('किलोमीटर प्रति घंटा')),
      findsOneWidget,
    );
    handle.dispose();
  });

  testWidgets('is not a button', (tester) async {
    final handle = tester.ensureSemantics();
    await pumpTile(tester);

    final data = tester
        .getSemantics(find.byType(DayDetailSlotTile))
        .getSemanticsData();
    expect(data.hasAction(SemanticsAction.tap), isFalse);
    expect(data.flagsCollection.isButton, isFalse);
    handle.dispose();
  });

  testWidgets('does not overflow at text scale 2.0 on a 320 wide screen', (
    tester,
  ) async {
    useSmallScreen(tester);

    await pumpTile(tester, textScale: 2);
    expect(tester.takeException(), isNull);

    await pumpTile(
      tester,
      textScale: 2,
      units: metricHi,
      locale: const Locale('hi'),
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('grows the time column instead of clipping it at 2.0', (
    tester,
  ) async {
    useSmallScreen(tester);
    await pumpTile(tester, textScale: 2);

    expect(
      tester.getSize(find.text('18:00')).width,
      greaterThan(DayDetailSlotTile.timeWidth),
    );
    expect(tester.takeException(), isNull);
  });
}
