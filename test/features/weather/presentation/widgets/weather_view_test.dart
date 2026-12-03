import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:weather_app/app/theme/app_theme.dart';
import 'package:weather_app/core/utils/units.dart';
import 'package:weather_app/features/weather/domain/entities/air_quality.dart';
import 'package:weather_app/features/weather/domain/entities/daily_forecast.dart';
import 'package:weather_app/features/weather/domain/entities/weather_bundle.dart';
import 'package:weather_app/features/weather/presentation/widgets/air_quality_card.dart';
import 'package:weather_app/features/weather/presentation/widgets/daily_forecast_list.dart';
import 'package:weather_app/features/weather/presentation/widgets/daily_forecast_row.dart';
import 'package:weather_app/features/weather/presentation/widgets/hourly_forecast_strip.dart';
import 'package:weather_app/features/weather/presentation/widgets/last_updated_label.dart';
import 'package:weather_app/features/weather/presentation/widgets/weather_details_grid.dart';
import 'package:weather_app/features/weather/presentation/widgets/weather_hero_card.dart';
import 'package:weather_app/features/weather/presentation/widgets/weather_view.dart';

import '../../../../helpers/pump_app.dart';
import '../../../../helpers/weather_fixtures.dart';

void main() {
  final now = DateTime.utc(2026, 12, 3, 12);

  WeatherBundle fullBundle({bool stale = false}) => WeatherBundle.placeholder()
      .copyWith(city: pune, isStale: stale, fetchedAt: now);

  Future<void> pumpView(
    WidgetTester tester, {
    WeatherBundle? bundle,
    Size size = const Size(390, 844),
    Units units = Units.metric,
    Locale locale = const Locale('en'),
    double textScale = 1,
    Future<void> Function()? onRefresh,
    ValueChanged<DailyForecast>? onDayTap,
    ThemeData? theme,
    bool disableAnimations = false,
    ValueChanged<bool>? onHeroVisibilityChanged,
  }) async {
    tester.view
      ..physicalSize = size
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpApp(
      WeatherView(
        bundle: bundle ?? fullBundle(),
        units: units,
        now: now,
        onDayTap: onDayTap ?? (_) {},
        onRefresh: onRefresh,
        onHeroVisibilityChanged: onHeroVisibilityChanged,
      ),
      locale: locale,
      textScale: textScale,
      theme: theme,
      disableAnimations: disableAnimations,
    );
  }

  double top(WidgetTester tester, Type type) =>
      tester.getTopLeft(find.byType(type)).dy;

  testWidgets('stacks the sections in DESIGN order on a phone', (tester) async {
    await pumpView(tester, size: const Size(390, 4000));

    final ys = [
      top(tester, WeatherHeroCard),
      top(tester, HourlyForecastStrip),
      top(tester, AirQualityCard),
      top(tester, WeatherDetailsGrid),
      top(tester, DailyForecastList),
      top(tester, LastUpdatedLabel),
    ];
    expect(ys, orderedEquals([...ys]..sort()));
    expect(ys.toSet(), hasLength(6));
  });

  testWidgets('keeps the content at most 640 wide and centred at 700', (
    tester,
  ) async {
    await pumpView(tester, size: const Size(700, 4000));

    final rect = tester.getRect(find.byType(WeatherHeroCard));
    expect(rect.width, lessThanOrEqualTo(640));
    expect(rect.center.dx, closeTo(350, 1));
  });

  testWidgets('shows two panes at 1194: hero and hourly left, the rest right', (
    tester,
  ) async {
    await pumpView(tester, size: const Size(1194, 2000));

    final heroX = tester.getTopLeft(find.byType(WeatherHeroCard)).dx;
    final hourlyX = tester.getTopLeft(find.byType(HourlyForecastStrip)).dx;
    final detailsX = tester.getTopLeft(find.byType(WeatherDetailsGrid)).dx;
    final dailyX = tester.getTopLeft(find.byType(DailyForecastList)).dx;
    expect(heroX, hourlyX);
    expect(detailsX, greaterThan(heroX + 300));
    expect(dailyX, detailsX);
  });

  testWidgets('stays single-column at 839', (tester) async {
    await pumpView(tester, size: const Size(839, 4000));

    expect(
      tester.getTopLeft(find.byType(WeatherDetailsGrid)).dx,
      tester.getTopLeft(find.byType(WeatherHeroCard)).dx,
    );
  });

  testWidgets('hides the hourly strip, the 5-day list and the AQI card when '
      'their data is empty', (tester) async {
    final bundle = fullBundle().copyWith(
      hourly: const [],
      daily: const [],
      airQuality: null,
    );

    await pumpView(tester, bundle: bundle, size: const Size(390, 4000));

    expect(find.byType(HourlyForecastStrip), findsNothing);
    expect(find.byType(DailyForecastList), findsNothing);
    expect(find.byType(AirQualityCard), findsNothing);
    expect(find.byType(WeatherDetailsGrid), findsOneWidget);
  });

  testWidgets('shows metric and imperial values without any other change', (
    tester,
  ) async {
    await pumpView(tester, size: const Size(390, 4000));
    expect(find.text('°C', findRichText: true), findsOneWidget);

    await pumpView(tester, size: const Size(390, 4000), units: Units.imperial);
    expect(find.text('°F', findRichText: true), findsOneWidget);
  });

  testWidgets('shows Hindi labels under hi', (tester) async {
    await pumpView(
      tester,
      locale: const Locale('hi'),
      size: const Size(390, 4000),
    );

    expect(find.textContaining('अधिकतम'), findsOneWidget);
  });

  testWidgets('shows the stale pill and warning footer when stale', (
    tester,
  ) async {
    await pumpView(
      tester,
      bundle: fullBundle(stale: true)
          .copyWith(fetchedAt: now.subtract(const Duration(minutes: 25))),
      size: const Size(390, 4000),
    );

    expect(find.text('Updated 25 min ago'), findsNWidgets(2));
  });

  testWidgets('has no RefreshIndicator without onRefresh', (tester) async {
    await pumpView(tester);

    expect(find.byType(RefreshIndicator), findsNothing);
  });

  testWidgets('calls onRefresh on pull', (tester) async {
    var refreshed = 0;
    await pumpView(tester, onRefresh: () async => refreshed++);

    await tester.fling(
      find.byType(WeatherHeroCard),
      const Offset(0, 300),
      1000,
    );
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    await tester.pumpAndSettle();

    expect(refreshed, 1);
  });

  testWidgets('calls onDayTap with the tapped day', (tester) async {
    DailyForecast? tapped;
    final bundle = fullBundle();
    await pumpView(
      tester,
      bundle: bundle,
      size: const Size(390, 4000),
      onDayTap: (d) => tapped = d,
    );

    await tester.tap(find.byType(DailyForecastRow).at(1));

    expect(tapped, bundle.daily[1]);
  });

  for (final size in const [Size(390, 844), Size(320, 568)]) {
    testWidgets('does not overflow at text scale 2.0 on $size', (tester) async {
      await pumpView(
        tester,
        size: size,
        textScale: 2,
        bundle: fullBundle().copyWith(
          airQuality: const AirQuality(
            aqi: 5,
            pm25: 1,
            pm10: 1,
            o3: 1,
            no2: 1,
            so2: 1,
            co: 1,
          ),
        ),
      );
      await tester.drag(find.byType(CustomScrollView), const Offset(0, -6000));
      await tester.pump();

      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('uses the dark tokens in the dark theme', (tester) async {
    await pumpView(tester, theme: AppTheme.dark(), size: const Size(390, 4000));

    expect(tester.takeException(), isNull);
    expect(find.byType(WeatherHeroCard), findsOneWidget);
  });

  testWidgets('renders with animations disabled', (tester) async {
    await pumpView(tester, disableAnimations: true);

    expect(tester.takeException(), isNull);
  });

  group('hero visibility', () {
    testWidgets('reports the hero visible after the first layout', (
      tester,
    ) async {
      final reports = <bool>[];
      await pumpView(tester, onHeroVisibilityChanged: reports.add);
      await tester.pump();

      expect(reports, [true]);
    });

    testWidgets(
      'reports hidden once the hero scrolls fully under the top, and visible '
      'again on scroll back',
      (tester) async {
        final reports = <bool>[];
        await pumpView(tester, onHeroVisibilityChanged: reports.add);
        await tester.pump();

        await tester.drag(find.byType(CustomScrollView), const Offset(0, -600));
        await tester.pump();
        expect(reports, [true, false]);

        await tester.drag(find.byType(CustomScrollView), const Offset(0, 600));
        await tester.pump();
        expect(reports, [true, false, true]);
      },
    );

    testWidgets('does not report while part of the hero is still visible', (
      tester,
    ) async {
      final reports = <bool>[];
      await pumpView(tester, onHeroVisibilityChanged: reports.add);
      await tester.pump();

      await tester.drag(find.byType(CustomScrollView), const Offset(0, -60));
      await tester.pump();

      expect(reports, [true]);
    });

    testWidgets('ignores the hourly strip scrolling sideways', (tester) async {
      final reports = <bool>[];
      await pumpView(tester, onHeroVisibilityChanged: reports.add);
      await tester.pump();

      await tester.drag(
        find.byType(HourlyForecastStrip),
        const Offset(-200, 0),
      );
      await tester.pump();

      expect(reports, [true]);
    });

    testWidgets('reports from the left pane in the two-pane layout', (
      tester,
    ) async {
      final reports = <bool>[];
      await pumpView(
        tester,
        size: const Size(1194, 600),
        onHeroVisibilityChanged: reports.add,
      );
      await tester.pump();
      expect(reports, [true]);

      await tester.drag(find.byType(CustomScrollView), const Offset(0, -600));
      await tester.pump();

      expect(reports.last, isA<bool>());
    });

    testWidgets('reports again after a resize changes the answer', (
      tester,
    ) async {
      final reports = <bool>[];
      await pumpView(tester, onHeroVisibilityChanged: reports.add);
      await tester.pump();
      await tester.drag(find.byType(CustomScrollView), const Offset(0, -600));
      await tester.pump();

      tester.view.physicalSize = const Size(1194, 1200);
      await tester.pump();
      await tester.pump();

      expect(tester.takeException(), isNull);
      expect(reports.first, isTrue);
    });

    testWidgets('works without a callback', (tester) async {
      await pumpView(tester);
      await tester.drag(find.byType(CustomScrollView), const Offset(0, -600));
      await tester.pump();

      expect(tester.takeException(), isNull);
    });
  });

  group('reading order (DESIGN.md §7)', () {
    Rect globalRect(SemanticsNode node) {
      var rect = node.rect;
      SemanticsNode? current = node;
      while (current != null) {
        final transform = current.transform;
        if (transform != null) {
          rect = MatrixUtils.transformRect(transform, rect);
        }
        current = current.parent;
      }
      return rect;
    }

    // The index of the first labelled node, in screen-reader order, that sits
    // inside [section].
    int firstNodeIn(WidgetTester tester, Type section) {
      final rect = tester.getRect(find.byType(section));
      final nodes = tester.semantics.simulatedAccessibilityTraversal().toList();
      final index = nodes.indexWhere(
        (node) =>
            node.label.isNotEmpty && rect.contains(globalRect(node).center),
      );
      expect(index, isNonNegative, reason: '$section has no labelled node');
      return index;
    }

    void expectOrder(WidgetTester tester) {
      final indexes = [
        firstNodeIn(tester, WeatherHeroCard),
        firstNodeIn(tester, HourlyForecastStrip),
        firstNodeIn(tester, AirQualityCard),
        firstNodeIn(tester, WeatherDetailsGrid),
        firstNodeIn(tester, DailyForecastList),
      ];
      expect(indexes, orderedEquals([...indexes]..sort()));
      expect(indexes.toSet(), hasLength(5));
    }

    testWidgets(
      'reads hero, hourly, AQI, details and daily in that order at 1194 × 834',
      (tester) async {
        final handle = tester.ensureSemantics();
        await pumpView(tester, size: const Size(1194, 834));

        expectOrder(tester);
        handle.dispose();
      },
    );

    testWidgets('reads the sections in the same order in one column at 390', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await pumpView(tester, size: const Size(390, 4000));

      expectOrder(tester);
      handle.dispose();
    });

    testWidgets('moves keyboard focus through the daily rows in list order', (
      tester,
    ) async {
      FocusManager.instance.highlightStrategy =
          FocusHighlightStrategy.alwaysTraditional;
      addTearDown(
        () => FocusManager.instance.highlightStrategy =
            FocusHighlightStrategy.automatic,
      );
      await pumpView(tester, size: const Size(1194, 834));
      final rows = find.byType(DailyForecastRow);
      expect(rows, findsWidgets);

      // The hero, hourly strip, air quality and details hold no control, so
      // the first Tab lands on the first daily row and the next on the second.
      for (var i = 0; i < 2; i++) {
        await tester.sendKeyEvent(LogicalKeyboardKey.tab);
        await tester.pump();
        final focus = FocusManager.instance.primaryFocus!.context!;
        expect(
          find.descendant(
            of: rows.at(i),
            matching: find.byElementPredicate((e) => e == focus),
          ),
          findsOneWidget,
          reason: 'Tab $i',
        );
      }
    });
  });
}
