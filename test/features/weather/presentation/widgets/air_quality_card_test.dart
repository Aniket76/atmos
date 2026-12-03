import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:weather_app/app/theme/extensions/aqi_colors.dart';
import 'package:weather_app/features/weather/domain/entities/air_quality.dart';
import 'package:weather_app/features/weather/presentation/widgets/air_quality_card.dart';

import '../../../../helpers/pump_app.dart';

void main() {
  AirQuality reading(int aqi) => AirQuality(
    aqi: aqi,
    pm25: 28.7,
    pm10: 45.1,
    o3: 60.5,
    no2: 12.3,
    so2: 5,
    co: 320,
  );

  const labels = {
    1: 'Good',
    2: 'Fair',
    3: 'Moderate',
    4: 'Poor',
    5: 'Very poor',
  };

  for (final MapEntry(key: aqi, value: label) in labels.entries) {
    group('AQI $aqi', () {
      testWidgets('shows "$aqi · $label" on the AQI colour', (tester) async {
        await tester.pumpApp(AirQualityCard(airQuality: reading(aqi)));

        final pill = find.ancestor(
          of: find.text('$aqi · $label'),
          matching: find.byType(DecoratedBox),
        );
        final box = tester.widget<DecoratedBox>(pill.first);
        expect(
          (box.decoration as BoxDecoration).color,
          AqiColors.light.backgroundFor(aqi),
        );
      });

      testWidgets('makes segment $aqi the tall one', (tester) async {
        await tester.pumpApp(AirQualityCard(airQuality: reading(aqi)));

        for (var i = 1; i <= 5; i++) {
          final height = tester
              .getSize(find.byKey(ValueKey('aqi-segment-$i')))
              .height;
          expect(
            height,
            i == aqi
                ? AirQualityCard.activeSegmentHeight
                : AirQualityCard.segmentHeight,
          );
        }
      });

      testWidgets('reads "Air quality $aqi of 5, ${label.toLowerCase()}"', (
        tester,
      ) async {
        final handle = tester.ensureSemantics();
        await tester.pumpApp(AirQualityCard(airQuality: reading(aqi)));

        expect(
          find.bySemanticsLabel(
            'Air quality $aqi of 5, ${label.toLowerCase()}',
          ),
          findsOneWidget,
        );
        handle.dispose();
      });
    });
  }

  testWidgets('shows the four pollutants with µg/m³', (tester) async {
    await tester.pumpApp(AirQualityCard(airQuality: reading(3)));

    for (final text in ['PM2.5', 'PM10', 'O₃', 'NO₂', '29', '45', '61', '12']) {
      expect(find.text(text), findsOneWidget, reason: text);
    }
    expect(find.text('µg/m³'), findsNWidgets(4));
  });

  testWidgets('does not overflow at text scale 2.0 on 320 wide', (
    tester,
  ) async {
    tester.view
      ..physicalSize = const Size(320, 568)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await tester.pumpApp(
      SingleChildScrollView(child: AirQualityCard(airQuality: reading(5))),
      textScale: 2,
    );

    expect(tester.takeException(), isNull);
  });

  testWidgets('uses Hindi labels under hi', (tester) async {
    await tester.pumpApp(
      AirQualityCard(airQuality: reading(1)),
      locale: const Locale('hi'),
    );

    expect(find.text('1 · अच्छा'), findsOneWidget);
  });
}
