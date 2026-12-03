import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:weather_app/core/utils/unit_formatter.dart';
import 'package:weather_app/core/utils/units.dart';
import 'package:weather_app/features/weather/presentation/widgets/detail_tile.dart';
import 'package:weather_app/features/weather/presentation/widgets/sunrise_sunset_tile.dart';
import 'package:weather_app/features/weather/presentation/widgets/weather_details_grid.dart';

import '../../../../helpers/pump_app.dart';
import '../../../../helpers/weather_fixtures.dart';

void main() {
  const metric = UnitFormatter(units: Units.metric, locale: 'en');
  const imperial = UnitFormatter(units: Units.imperial, locale: 'en');
  // Noon UTC is 17:30 in Pune: between the 06:00 sunrise and 18:00 sunset.
  final midday = DateTime.utc(2026, 12, 3, 12);

  Future<void> pumpGrid(
    WidgetTester tester, {
    UnitFormatter units = metric,
    int? visibility = 10000,
    double textScale = 1,
    double width = 390,
    DateTime? at,
  }) async {
    tester.view
      ..physicalSize = Size(width, 1600)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpApp(
      SingleChildScrollView(
        child: WeatherDetailsGrid(
          current: currentWeather(visibility: visibility),
          now: at ?? midday,
          units: units,
        ),
      ),
      textScale: textScale,
    );
  }

  testWidgets('shows humidity, wind, pressure, visibility and cloud cover in '
      'metric', (tester) async {
    await pumpGrid(tester);

    expect(find.text('60%'), findsOneWidget);
    expect(find.text('14 km/h'), findsOneWidget);
    expect(find.text('1,012 hPa'), findsOneWidget);
    expect(find.text('10 km'), findsOneWidget);
    expect(find.text('40%'), findsOneWidget);
    expect(find.text('NW'), findsOneWidget);
  });

  testWidgets('shows imperial values', (tester) async {
    await pumpGrid(tester, units: imperial);

    expect(find.text('9 mph'), findsOneWidget);
    expect(find.text('29.88 inHg'), findsOneWidget);
    expect(find.text('6.2 mi'), findsOneWidget);
  });

  testWidgets('hides visibility when it is missing', (tester) async {
    await pumpGrid(tester, visibility: null);

    expect(find.text('Visibility'), findsNothing);
    expect(find.byType(DetailTile), findsNWidgets(4));
  });

  testWidgets('uses 2 columns on a phone, 3 when expanded, and 1 at text '
      'scale 1.6', (tester) async {
    int columnsOf() {
      final tiles = find.byType(DetailTile).evaluate().length;
      final firstTop = tester.getTopLeft(find.byType(DetailTile).first).dy;
      return find
          .byType(DetailTile)
          .evaluate()
          .map(
            (e) => tester.getTopLeft(find.byElementPredicate((x) => x == e)).dy,
          )
          .where((y) => y == firstTop)
          .length
          .clamp(1, tiles);
    }

    await pumpGrid(tester);
    expect(columnsOf(), 2);

    await pumpGrid(tester, width: 900);
    expect(columnsOf(), 3);

    await pumpGrid(tester, textScale: 1.6);
    expect(columnsOf(), 1);
  });

  testWidgets('reads the wind as one label', (tester) async {
    final handle = tester.ensureSemantics();
    await pumpGrid(tester);

    expect(
      find.bySemanticsLabel('Wind 14 kilometres per hour from north-west'),
      findsOneWidget,
    );
    handle.dispose();
  });

  testWidgets('shows sunrise and sunset in city time', (tester) async {
    await pumpGrid(tester);

    expect(find.text('06:00'), findsOneWidget);
    expect(find.text('18:00'), findsOneWidget);
  });

  group('SunArcPainter', () {
    SunArcPainter painter(double? progress) => SunArcPainter(
      progress: progress,
      arcColor: Colors.grey,
      sunColor: Colors.orange,
    );

    test('shows the sun dot only between sunrise and sunset', () {
      expect(painter(0.5).showDot, isTrue);
      expect(painter(0).showDot, isTrue);
      expect(painter(1).showDot, isTrue);
      expect(painter(1.2).showDot, isFalse);
      expect(painter(-0.1).showDot, isFalse);
      expect(painter(null).showDot, isFalse);
    });

    test('repaints only when an input changes', () {
      expect(painter(0.5).shouldRepaint(painter(0.5)), isFalse);
      expect(painter(0.5).shouldRepaint(painter(0.6)), isTrue);
      expect(
        painter(0.5).shouldRepaint(
          const SunArcPainter(
            progress: 0.5,
            arcColor: Colors.red,
            sunColor: Colors.orange,
          ),
        ),
        isTrue,
      );
    });

    testWidgets('puts sunrise and sunset at opposite edges', (tester) async {
      await tester.pumpApp(
        SunriseSunsetTile(
          sunrise: DateTime.utc(2026, 12, 3, 0, 30),
          sunset: DateTime.utc(2026, 12, 3, 12, 30),
          at: DateTime.utc(2026, 12, 3, 6),
          utcOffset: const Duration(hours: 5, minutes: 30),
        ),
      );

      final tile = tester.getRect(find.byType(SunriseSunsetTile));
      final rise = tester.getRect(find.text('Sunrise'));
      final set = tester.getRect(find.text('Sunset'));
      expect(rise.left - tile.left, lessThan(tile.width / 4));
      expect(tile.right - set.right, lessThan(tile.width / 4));
    });

    testWidgets('hides the sun dot at night', (tester) async {
      final night = DateTime.utc(2026, 12, 3, 20);
      await tester.pumpApp(
        SunriseSunsetTile(
          sunrise: DateTime.utc(2026, 12, 3, 0, 30),
          sunset: DateTime.utc(2026, 12, 3, 12, 30),
          at: night,
          utcOffset: const Duration(hours: 5, minutes: 30),
        ),
      );

      final paint = tester.widget<CustomPaint>(
        find
            .descendant(
              of: find.byType(SunriseSunsetTile),
              matching: find.byType(CustomPaint),
            )
            .first,
      );
      expect((paint.painter! as SunArcPainter).showDot, isFalse);
    });

    testWidgets('paints the arc and the sun without errors', (tester) async {
      await pumpGrid(tester);

      expect(tester.takeException(), isNull);
    });
  });

  testWidgets('does not overflow at text scale 2.0 on 320 wide', (
    tester,
  ) async {
    await pumpGrid(tester, textScale: 2, width: 320);

    expect(tester.takeException(), isNull);
  });
}
