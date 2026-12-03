import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:weather_app/app/theme/extensions/app_colors.dart';
import 'package:weather_app/core/utils/unit_formatter.dart';
import 'package:weather_app/core/utils/units.dart';
import 'package:weather_app/core/widgets/section_header.dart';
import 'package:weather_app/features/weather/domain/entities/daily_forecast.dart';
import 'package:weather_app/features/weather/presentation/widgets/daily_forecast_list.dart';
import 'package:weather_app/features/weather/presentation/widgets/daily_forecast_row.dart';
import 'package:weather_app/features/weather/presentation/widgets/last_updated_label.dart';
import 'package:weather_app/features/weather/presentation/widgets/temperature_range_bar.dart';

import '../../../../helpers/pump_app.dart';
import '../../../../helpers/weather_fixtures.dart';

void main() {
  const metric = UnitFormatter(units: Units.metric, locale: 'en');
  const imperial = UnitFormatter(units: Units.imperial, locale: 'en');
  // 2026-12-02 is a Wednesday.
  DailyForecast day({
    bool isToday = false,
    double min = 20,
    double max = 30,
    double pop = 0,
    int day = 2,
  }) => DailyForecast(
    date: DateTime.utc(2026, 12, day),
    min: min,
    max: max,
    dominantCondition: condition(800),
    slots: [slot(DateTime.utc(2026, 12, day, 9), pop: pop)],
    isToday: isToday,
  );

  group('TemperatureRangeBar', () {
    Future<void> pumpBar(
      WidgetTester tester, {
      required double min,
      required double max,
      required double rangeMin,
      required double rangeMax,
    }) => tester.pumpApp(
      Center(
        child: SizedBox(
          width: 200,
          child: TemperatureRangeBar(
            min: min,
            max: max,
            rangeMin: rangeMin,
            rangeMax: rangeMax,
          ),
        ),
      ),
    );

    Rect fill(WidgetTester tester) {
      final boxes = find.descendant(
        of: find.byType(TemperatureRangeBar),
        matching: find.byType(DecoratedBox),
      );
      return tester.getRect(boxes.last);
    }

    testWidgets('spans the day within the overall range', (tester) async {
      await pumpBar(tester, min: 15, max: 25, rangeMin: 10, rangeMax: 30);

      final track = tester.getRect(find.byType(TemperatureRangeBar));
      final rect = fill(tester);
      expect(rect.left - track.left, closeTo(50, 0.01));
      expect(rect.width, closeTo(100, 0.01));
    });

    testWidgets('fills the track when the overall range is zero', (
      tester,
    ) async {
      await pumpBar(tester, min: 20, max: 20, rangeMin: 20, rangeMax: 20);

      expect(fill(tester).width, closeTo(200, 0.01));
    });

    testWidgets('draws a zero-width day at its position when min == max', (
      tester,
    ) async {
      await pumpBar(tester, min: 20, max: 20, rangeMin: 10, rangeMax: 30);

      final track = tester.getRect(find.byType(TemperatureRangeBar));
      final rect = fill(tester);
      expect(rect.width, 0);
      expect(rect.left - track.left, closeTo(100, 0.01));
    });
  });

  group('DailyForecastRow', () {
    Future<void> pumpRow(
      WidgetTester tester,
      DailyForecast d, {
      UnitFormatter units = metric,
      VoidCallback? onTap,
      double textScale = 1,
    }) => tester.pumpApp(
      DailyForecastRow(
        day: d,
        units: units,
        rangeMin: 10,
        rangeMax: 35,
        onTap: onTap ?? () {},
      ),
      textScale: textScale,
    );

    testWidgets('shows Today for today and the short weekday otherwise', (
      tester,
    ) async {
      await pumpRow(tester, day(isToday: true));
      expect(find.text('Today'), findsOneWidget);

      await pumpRow(tester, day());
      expect(find.text('Wed'), findsOneWidget);
    });

    testWidgets('hides the rain chance under 10 %', (tester) async {
      await pumpRow(tester, day(pop: 0.09));

      expect(find.text('9%'), findsNothing);
    });

    testWidgets('shows 10 % and above in the rain colour', (tester) async {
      await pumpRow(tester, day(pop: 0.1));

      final text = tester.widget<Text>(find.text('10%'));
      expect(text.style?.color, AppColors.light.rain);
    });

    testWidgets('shows °F values with imperial units', (tester) async {
      await pumpRow(tester, day(), units: imperial);

      expect(find.text('68°'), findsOneWidget);
      expect(find.text('86°'), findsOneWidget);
    });

    testWidgets('calls onTap', (tester) async {
      var taps = 0;
      await pumpRow(tester, day(), onTap: () => taps++);

      await tester.tap(find.byType(DailyForecastRow));

      expect(taps, 1);
    });

    testWidgets('is at least 56 high', (tester) async {
      await pumpRow(tester, day());

      expect(
        tester.getSize(find.byType(DailyForecastRow)).height,
        greaterThanOrEqualTo(56),
      );
    });

    testWidgets('has one button label with the day, range and condition', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await pumpRow(tester, day());

      expect(
        tester.getSemantics(find.byType(DailyForecastRow)),
        isSemantics(
          isButton: true,
          label: 'Wed, high 30, low 20, Clear, opens details',
          hasTapAction: true,
        ),
      );
      handle.dispose();
    });

    testWidgets('does not overflow at text scale 2.0 on 320 wide', (
      tester,
    ) async {
      tester.view
        ..physicalSize = const Size(320, 568)
        ..devicePixelRatio = 1;
      addTearDown(tester.view.reset);

      await pumpRow(tester, day(isToday: true, pop: 0.6), textScale: 2);

      expect(tester.takeException(), isNull);
    });
  });

  group('DailyForecastList', () {
    testWidgets('shows up to 5 rows under the 5-day header', (tester) async {
      await tester.pumpApp(
        SingleChildScrollView(
          child: DailyForecastList(
            days: [
              for (var i = 0; i < 5; i++) day(day: 3 + i, isToday: i == 0),
            ],
            units: metric,
            onDayTap: (_) {},
          ),
        ),
      );

      expect(find.byType(DailyForecastRow), findsNWidgets(5));
      expect(find.byType(SectionHeader), findsOneWidget);
    });

    testWidgets('calls onDayTap with the tapped day', (tester) async {
      DailyForecast? tapped;
      final days = [day(isToday: true, day: 3), day(day: 4)];
      await tester.pumpApp(
        DailyForecastList(
          days: days,
          units: metric,
          onDayTap: (d) => tapped = d,
        ),
      );

      await tester.tap(find.byType(DailyForecastRow).last);

      expect(tapped, days.last);
    });
  });

  group('LastUpdatedLabel', () {
    final fetched = DateTime.utc(2026, 12, 3, 6);

    Future<void> pumpLabel(
      WidgetTester tester,
      Duration age, {
      bool stale = false,
    }) => tester.pumpApp(
      LastUpdatedLabel(
        fetchedAt: fetched,
        now: fetched.add(age),
        isStale: stale,
      ),
    );

    testWidgets('says just now in ink-faint when fresh', (tester) async {
      await pumpLabel(tester, const Duration(seconds: 10));

      final text = tester.widget<Text>(find.text('Updated just now'));
      expect(text.style?.color, AppColors.light.inkFaint);
      expect(find.byIcon(Icons.schedule_rounded), findsNothing);
    });

    testWidgets('shows minutes, hours and days', (tester) async {
      await pumpLabel(tester, const Duration(minutes: 5));
      expect(find.text('Updated 5 min ago'), findsOneWidget);
      await pumpLabel(tester, const Duration(hours: 3));
      expect(find.text('Updated 3 h ago'), findsOneWidget);
      await pumpLabel(tester, const Duration(days: 2));
      expect(find.text('Updated 2 days ago'), findsOneWidget);
    });

    testWidgets('turns warning with a clock icon when stale', (tester) async {
      await pumpLabel(tester, const Duration(minutes: 25), stale: true);

      final text = tester.widget<Text>(find.text('Updated 25 min ago'));
      expect(text.style?.color, AppColors.light.warning);
      expect(find.byIcon(Icons.schedule_rounded), findsOneWidget);
    });
  });
}
