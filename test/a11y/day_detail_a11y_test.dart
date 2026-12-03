import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:weather_app/app/theme/app_theme.dart';
import 'package:weather_app/core/di/injection.dart';
import 'package:weather_app/features/settings/presentation/cubit/app_settings_cubit.dart';
import 'package:weather_app/features/weather/domain/entities/daily_forecast.dart';
import 'package:weather_app/features/weather/presentation/pages/day_detail_page.dart';

import '../helpers/a11y.dart';
import '../helpers/app_settings_cubit_helper.dart';
import '../helpers/pump_app.dart';
import '../helpers/weather_fixtures.dart';

class _MockStackRouter extends Mock implements StackRouter;

void main() {
  const ist = Duration(hours: 5, minutes: 30);
  final slots = [
    slot(DateTime.utc(2026, 11, 30, 18, 30), temp: 21),
    slot(DateTime.utc(2026, 11, 30, 21, 30), temp: 24, code: 802, pop: 0.2),
    slot(DateTime.utc(2026, 12, 1, 0, 30), temp: 27, isDay: false),
    slot(DateTime.utc(2026, 12, 1, 3, 30), temp: 30, code: 500, pop: 0.6),
  ];

  late _MockStackRouter router;
  late AppSettingsCubit settings;

  setUp(() async {
    await getIt.reset();
    router = _MockStackRouter();
    when(() => router.maybePop<Object?>()).thenAnswer((_) async => true);
    settings = testAppSettingsCubit();
  });

  tearDown(() async {
    await settings.close();
    await getIt.reset();
  });

  Future<void> pumpDay(
    WidgetTester tester, {
    required DailyForecast day,
    required ThemeData theme,
    required Size size,
  }) async {
    setSurface(tester, size);
    await tester.pumpApp(
      BlocProvider<AppSettingsCubit>.value(
        value: settings,
        child: StackRouterScope(
          controller: router,
          stateHash: 0,
          child: DayDetailPage(day: day, city: pune, utcOffset: ist),
        ),
      ),
      theme: theme,
    );
    await tester.pumpAndSettle();
  }

  group('Day detail accessibility', () {
    for (final theme in {
      'light': AppTheme.light,
      'dark': AppTheme.dark,
    }.entries) {
      for (final size in [phone, tablet]) {
        testWidgets('a day with slots meets the tap target, label and contrast '
            'guidelines (${theme.key}, ${size.width})', (tester) async {
          await pumpDay(
            tester,
            day: dailyForecast(slots: slots),
            theme: theme.value(),
            size: size,
          );

          await expectAccessible(tester);
        });

        testWidgets('a day without slots meets the guidelines '
            '(${theme.key}, ${size.width})', (tester) async {
          await pumpDay(
            tester,
            day: dailyForecast(),
            theme: theme.value(),
            size: size,
          );

          await expectAccessible(tester);
        });
      }
    }
  });
}
