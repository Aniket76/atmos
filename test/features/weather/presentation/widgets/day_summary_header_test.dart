import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:weather_app/app/theme/app_theme.dart';
import 'package:weather_app/app/theme/extensions/condition_colors.dart';
import 'package:weather_app/app/theme/extensions/condition_tint.dart';
import 'package:weather_app/core/utils/unit_formatter.dart';
import 'package:weather_app/core/utils/units.dart';
import 'package:weather_app/features/weather/presentation/widgets/day_summary_header.dart';

import '../../../../helpers/pump_app.dart';
import '../../../../helpers/weather_fixtures.dart';

void main() {
  const metric = UnitFormatter(units: Units.metric, locale: 'en');
  const imperial = UnitFormatter(units: Units.imperial, locale: 'en');
  const metricHi = UnitFormatter(units: Units.metric, locale: 'hi');

  Future<void> pumpHeader(
    WidgetTester tester, {
    int code = 800,
    bool isToday = false,
    UnitFormatter units = metric,
    Locale locale = const Locale('en'),
    double textScale = 1,
    ThemeData? theme,
  }) => tester.pumpApp(
    DaySummaryHeader(
      day: dailyForecast(code: code, isToday: isToday),
      units: units,
    ),
    locale: locale,
    textScale: textScale,
    theme: theme,
  );

  Color fill(WidgetTester tester) {
    final box = tester.widget<DecoratedBox>(
      find.descendant(
        of: find.byType(DaySummaryHeader),
        matching: find.byType(DecoratedBox),
      ),
    );
    return (box.decoration as BoxDecoration).color!;
  }

  void useSmallScreen(WidgetTester tester) {
    tester.view.physicalSize = const Size(320, 568);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
  }

  testWidgets('shows the full weekday, date, high and low, and condition', (
    tester,
  ) async {
    await pumpHeader(tester);

    expect(find.text('Tuesday'), findsOneWidget);
    expect(find.text('December 1'), findsOneWidget);
    expect(find.text('H 30° · L 20°'), findsOneWidget);
    expect(find.text('Clear'), findsOneWidget);
  });

  testWidgets('says Today when the day is today', (tester) async {
    await pumpHeader(tester, isToday: true);

    expect(find.text('Today'), findsOneWidget);
    expect(find.text('December 1'), findsOneWidget);
  });

  testWidgets('draws a 64 dp day icon', (tester) async {
    await pumpHeader(tester);

    expect(tester.getSize(find.byType(SvgPicture)), const Size(64, 64));
  });

  testWidgets('fills the container with the condition tint', (tester) async {
    const light = ConditionColors.light;
    for (final (code, key) in [
      (800, ConditionTintKey.clearDay),
      (500, ConditionTintKey.rain),
      (211, ConditionTintKey.thunder),
    ]) {
      await pumpHeader(tester, code: code);

      expect(fill(tester), light.of(key).container);
    }
    expect(
      light.of(ConditionTintKey.clearDay).container,
      isNot(light.of(ConditionTintKey.clearNight).container),
    );
  });

  testWidgets('draws every text in onContainer or onContainerMuted', (
    tester,
  ) async {
    await pumpHeader(tester, code: 500);

    final tint = ConditionColors.light.of(ConditionTintKey.rain);
    final colors = tester
        .widgetList<Text>(
          find.descendant(
            of: find.byType(DaySummaryHeader),
            matching: find.byType(Text),
          ),
        )
        .map((t) => t.style?.color)
        .toSet();
    expect(colors, {tint.onContainer, tint.onContainerMuted});
  });

  testWidgets('converts the high and low to imperial', (tester) async {
    await pumpHeader(tester, units: imperial);

    expect(find.text('H 86° · L 68°'), findsOneWidget);
  });

  testWidgets('renders in Hindi', (tester) async {
    await pumpHeader(tester, units: metricHi, locale: const Locale('hi'));

    expect(find.text('मंगलवार'), findsOneWidget);
    expect(find.text('1 दिसंबर'), findsOneWidget);
    expect(find.text('अधिकतम 30° · न्यूनतम 20°'), findsOneWidget);
  });

  testWidgets('exposes one merged label and hides its children', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    await pumpHeader(tester);

    expect(
      find.bySemanticsLabel('Tuesday, December 1, clear, high 30, low 20'),
      findsOneWidget,
    );
    expect(find.bySemanticsLabel('Tuesday'), findsNothing);
    handle.dispose();
  });

  testWidgets('moves the icon below the text at text scale 1.6', (
    tester,
  ) async {
    await pumpHeader(tester);
    expect(
      tester.getTopLeft(find.byType(SvgPicture)).dx,
      greaterThan(tester.getTopRight(find.text('Tuesday')).dx),
    );

    await pumpHeader(tester, textScale: 1.6);
    expect(
      tester.getTopLeft(find.byType(SvgPicture)).dy,
      greaterThan(tester.getBottomLeft(find.text('Clear')).dy),
    );
  });

  testWidgets('does not overflow at text scale 2.0 on a 320 wide screen', (
    tester,
  ) async {
    useSmallScreen(tester);

    await pumpHeader(tester, textScale: 2);
    expect(tester.takeException(), isNull);

    await pumpHeader(
      tester,
      textScale: 2,
      units: metricHi,
      locale: const Locale('hi'),
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('uses the dark tint in the dark theme', (tester) async {
    await pumpHeader(tester, theme: AppTheme.dark());

    expect(
      fill(tester),
      ConditionColors.dark.of(ConditionTintKey.clearDay).container,
    );
  });

  testWidgets('does not animate', (tester) async {
    await pumpHeader(tester);

    expect(
      find.descendant(
        of: find.byType(DaySummaryHeader),
        matching: find.byWidgetPredicate((w) => w is ImplicitlyAnimatedWidget),
      ),
      findsNothing,
    );
  });
}
