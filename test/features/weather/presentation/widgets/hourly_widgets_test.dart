import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:weather_app/app/theme/extensions/app_colors.dart';
import 'package:weather_app/core/utils/unit_formatter.dart';
import 'package:weather_app/core/utils/units.dart';
import 'package:weather_app/features/weather/presentation/widgets/hourly_forecast_strip.dart';
import 'package:weather_app/features/weather/presentation/widgets/hourly_tile.dart';

import '../../../../helpers/pump_app.dart';
import '../../../../helpers/weather_fixtures.dart';

void main() {
  const metric = UnitFormatter(units: Units.metric, locale: 'en');
  const imperial = UnitFormatter(units: Units.imperial, locale: 'en');
  // 12:30 UTC is 18:00 in +05:30.
  final noon = DateTime.utc(2026, 12, 3, 12, 30);

  Future<void> pumpStrip(
    WidgetTester tester, {
    UnitFormatter units = metric,
    double textScale = 1,
    List<double> pops = const [0.2],
    bool night = false,
  }) => tester.pumpApp(
    HourlyForecastStrip(
      current: currentWeather(),
      slots: [
        for (var i = 0; i < 7; i++)
          slot(
            noon.add(Duration(hours: 3 * i)),
            temp: 27,
            code: 802,
            pop: i < pops.length ? pops[i] : 0,
            isDay: !night,
          ),
      ],
      units: units,
    ),
    textScale: textScale,
  );

  testWidgets('labels the first tile Now from the current weather', (
    tester,
  ) async {
    await pumpStrip(tester);

    expect(find.byType(HourlyTile), findsNWidgets(8));
    expect(
      tester.widget<HourlyTile>(find.byType(HourlyTile).first).isNow,
      true,
    );
    expect(find.text('Now'), findsOneWidget);
    expect(find.text('28°'), findsOneWidget);
  });

  testWidgets('shows 7 forecast tiles in city time', (tester) async {
    await pumpStrip(tester);

    expect(find.text('18:00'), findsOneWidget);
    expect(find.text('21:00'), findsOneWidget);
  });

  testWidgets('uses the night icon for a night slot', (tester) async {
    await pumpStrip(tester, night: true);

    final pictures = tester.widgetList<SvgPicture>(find.byType(SvgPicture));
    final names = pictures
        .map((p) => (p.bytesLoader as SvgAssetLoader).assetName)
        .toList();
    expect(names.where((n) => n.contains('night')), hasLength(7));
    expect(names.first, contains('day'));
  });

  testWidgets('hides rain under 10 % and shows it in the rain colour', (
    tester,
  ) async {
    await pumpStrip(tester, pops: [0.09, 0.2]);

    expect(find.text('9%'), findsNothing);
    final text = tester.widget<Text>(find.text('20%'));
    expect(text.style?.color, AppColors.light.rain);
  });

  testWidgets('gives each tile one merged label', (tester) async {
    final handle = tester.ensureSemantics();
    await pumpStrip(tester);

    expect(
      find.bySemanticsLabel(
        '18:00, 27 degrees, Partly cloudy, 20 percent chance of rain',
      ),
      findsOneWidget,
    );
    expect(
      find.bySemanticsLabel('Now, 28 degrees, Partly cloudy'),
      findsOneWidget,
    );
    handle.dispose();
  });

  testWidgets('grows taller at text scale 1.3 without clipping', (
    tester,
  ) async {
    await pumpStrip(tester);
    final base = tester.getSize(find.byType(HourlyTile).first);

    await pumpStrip(tester, textScale: 1.3);
    final scaled = tester.getSize(find.byType(HourlyTile).first);

    expect(scaled.height, greaterThan(base.height));
    expect(scaled.width, base.width);
    expect(tester.takeException(), isNull);
  });

  testWidgets('shows °F in imperial', (tester) async {
    await pumpStrip(tester, units: imperial);

    expect(find.text('82°'), findsOneWidget);
    expect(find.text('81°'), findsNWidgets(7));
  });
}
