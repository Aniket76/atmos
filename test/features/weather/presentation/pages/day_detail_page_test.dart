import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:skeletonizer/skeletonizer.dart';
import 'package:weather_app/app/theme/app_theme.dart';
import 'package:weather_app/core/di/injection.dart';
import 'package:weather_app/core/l10n/l10n.dart';
import 'package:weather_app/core/utils/units.dart';
import 'package:weather_app/core/widgets/app_error_view.dart';
import 'package:weather_app/core/widgets/section_header.dart';
import 'package:weather_app/features/settings/domain/entities/app_settings.dart';
import 'package:weather_app/features/settings/presentation/cubit/app_settings_cubit.dart';
import 'package:weather_app/features/weather/domain/entities/daily_forecast.dart';
import 'package:weather_app/features/weather/presentation/pages/day_detail_page.dart';
import 'package:weather_app/features/weather/presentation/widgets/day_detail_slot_tile.dart';
import 'package:weather_app/features/weather/presentation/widgets/day_summary_header.dart';

import '../../../../helpers/pump_app.dart';
import '../../../../helpers/weather_fixtures.dart';

class _MockStackRouter extends Mock implements StackRouter;

/// Lets a test change the settings the way F8's update methods will.
class _TestAppSettingsCubit extends AppSettingsCubit {
  new(super.initialState);

  void set(AppSettings settings) => emit(settings);
}

void main() {
  const ist = Duration(hours: 5, minutes: 30);
  final hi = lookupAppLocalizations(const Locale('hi'));
  // 18:30, 21:30, 00:30 and 03:30 UTC are 00:00, 03:00, 06:00 and 09:00 IST.
  final fourSlots = [
    slot(DateTime.utc(2026, 11, 30, 18, 30), temp: 21),
    slot(DateTime.utc(2026, 11, 30, 21, 30), temp: 24, code: 802, pop: 0.2),
    slot(DateTime.utc(2026, 12, 1, 0, 30), temp: 27, isDay: false),
    slot(DateTime.utc(2026, 12, 1, 3, 30), temp: 30, code: 500, pop: 0.6),
  ];

  late _MockStackRouter router;
  late _TestAppSettingsCubit settings;

  setUp(() async {
    // Nothing is registered, so a getIt call in the page would throw.
    await getIt.reset();
    router = _MockStackRouter();
    when(() => router.maybePop<Object?>()).thenAnswer((_) async => true);
    settings = _TestAppSettingsCubit(AppSettings.defaults);
  });

  tearDown(() async {
    await settings.close();
    await getIt.reset();
  });

  Future<void> pumpPage(
    WidgetTester tester, {
    DailyForecast? day,
    Size size = const Size(390, 844),
    Locale locale = const Locale('en'),
    double textScale = 1,
    bool disableAnimations = false,
    ThemeData? theme,
  }) async {
    tester.view
      ..physicalSize = size
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpApp(
      BlocProvider<AppSettingsCubit>.value(
        value: settings,
        child: StackRouterScope(
          controller: router,
          stateHash: 0,
          child: DayDetailPage(
            day: day ?? dailyForecast(slots: fourSlots),
            city: pune,
            utcOffset: ist,
          ),
        ),
      ),
      locale: locale,
      textScale: textScale,
      disableAnimations: disableAnimations,
      theme: theme,
    );
  }

  List<DayDetailSlotTile> tiles(WidgetTester tester) => tester
      .widgetList<DayDetailSlotTile>(find.byType(DayDetailSlotTile))
      .toList();

  testWidgets('keeps the day, city and offset it was given', (tester) async {
    final day = dailyForecast(slots: fourSlots);
    await pumpPage(tester, day: day);

    final page = tester.widget<DayDetailPage>(find.byType(DayDetailPage));
    expect(page.day, day);
    expect(page.city, pune);
    expect(page.utcOffset, ist);
  });

  testWidgets('draws content on the first frame with nothing in getIt', (
    tester,
  ) async {
    await pumpPage(tester);

    expect(find.byType(DaySummaryHeader), findsOneWidget);
    expect(find.byType(DayDetailSlotTile), findsNWidgets(4));
    expect(find.byType(Skeletonizer), findsNothing);
    expect(find.byType(CircularProgressIndicator), findsNothing);
    expect(find.byType(AppErrorView), findsNothing);
  });

  testWidgets('shows the full weekday and the city in the app bar', (
    tester,
  ) async {
    await pumpPage(tester);

    final bar = find.byType(AppBar);
    final day = tester.widget<Text>(
      find.descendant(of: bar, matching: find.text('Tuesday')),
    );
    final city = tester.widget<Text>(
      find.descendant(of: bar, matching: find.text('Pune')),
    );
    for (final text in [day, city]) {
      expect(text.maxLines, 1);
      expect(text.overflow, TextOverflow.ellipsis);
    }
    expect(city.style?.color, AppTheme.light().colorScheme.onSurfaceVariant);
  });

  testWidgets('says Today in the app bar and the header for today', (
    tester,
  ) async {
    await pumpPage(tester, day: dailyForecast(isToday: true, slots: fourSlots));

    expect(find.text('Today'), findsNWidgets(2));
  });

  testWidgets('keeps the app bar neutral', (tester) async {
    await pumpPage(tester);

    final material = tester.widget<Material>(
      find
          .descendant(of: find.byType(AppBar), matching: find.byType(Material))
          .first,
    );
    expect(material.color, AppTheme.light().colorScheme.surface);
  });

  testWidgets('pops through the router when back is tapped', (tester) async {
    await pumpPage(tester);

    await tester.tap(find.byType(BackButton));

    verify(() => router.maybePop<Object?>()).called(1);
  });

  testWidgets('shows the header, the section and one tile per slot in order', (
    tester,
  ) async {
    await pumpPage(tester);

    expect(find.text('EVERY 3 HOURS'), findsOneWidget);
    expect(find.byType(DayDetailSlotTile), findsNWidgets(4));
    expect(
      find.descendant(of: find.byType(Card), matching: find.byType(Divider)),
      findsNWidgets(3),
    );
    final times = ['00:00', '03:00', '06:00', '09:00'];
    final ys = [for (final t in times) tester.getTopLeft(find.text(t)).dy];
    expect([...ys]..sort(), ys);
  });

  testWidgets('shows only the summary when the day has no slots', (
    tester,
  ) async {
    await pumpPage(tester, day: dailyForecast());

    expect(find.byType(DaySummaryHeader), findsOneWidget);
    expect(find.byType(SectionHeader), findsNothing);
    expect(find.byType(Card), findsNothing);
    expect(find.byType(DayDetailSlotTile), findsNothing);
  });

  testWidgets('re-renders in imperial when the units change', (tester) async {
    await pumpPage(tester);
    expect(find.text('27°'), findsOneWidget);

    settings.set(AppSettings.defaults.copyWith(units: Units.imperial));
    await tester.pump();

    expect(find.text('81°'), findsOneWidget);
    expect(find.text('27°'), findsNothing);
    expect(find.text('7 mph'), findsWidgets);
    verifyNoMoreInteractions(router);
  });

  testWidgets('renders in Hindi', (tester) async {
    await pumpPage(tester, locale: const Locale('hi'));

    expect(find.text('मंगलवार'), findsWidgets);
    expect(find.text(hi.everyThreeHours), findsOneWidget);
    expect(find.text(hi.condClear), findsWidgets);
  });

  testWidgets('uses two-line tiles on a 390 wide phone', (tester) async {
    await pumpPage(tester);

    expect(tiles(tester).every((t) => !t.singleLine), isTrue);
  });

  for (final size in [const Size(700, 1000), const Size(1194, 834)]) {
    testWidgets('uses one-line tiles centred at 640 on a ${size.width} wide '
        'screen', (tester) async {
      await pumpPage(tester, size: size);

      expect(tiles(tester).every((t) => t.singleLine), isTrue);
      final header = find.byType(DaySummaryHeader);
      expect(tester.getSize(header).width, lessThanOrEqualTo(640));
      expect(tester.getCenter(header).dx, closeTo(size.width / 2, 1));
    });
  }

  testWidgets('pads the page 16, 24 and 32 by size class', (tester) async {
    for (final (size, pad) in [
      (const Size(390, 844), 16.0),
      (const Size(700, 1000), 24.0),
      (const Size(1194, 834), 32.0),
    ]) {
      await pumpPage(tester, size: size);

      final paddings = tester
          .widgetList<SliverPadding>(find.byType(SliverPadding))
          .map((p) => p.padding)
          .whereType<EdgeInsets>();
      expect(
        paddings.any((p) => p.left == pad && p.right == pad),
        isTrue,
        reason: 'width ${size.width}',
      );
    }
    await pumpPage(tester);
    expect(tester.getTopLeft(find.byType(DaySummaryHeader)).dx, 16);
  });

  testWidgets('uses two lines when the card is too narrow for one', (
    tester,
  ) async {
    await pumpPage(tester, size: const Size(600, 900));

    expect(tiles(tester).every((t) => !t.singleLine), isTrue);
  });

  testWidgets('switches medium tiles to two lines at text scale 1.6', (
    tester,
  ) async {
    await pumpPage(tester, size: const Size(700, 1000), textScale: 1.6);

    expect(tiles(tester).every((t) => !t.singleLine), isTrue);
  });

  testWidgets('does not overflow one-line tiles at 600 wide and scale 1.5', (
    tester,
  ) async {
    await pumpPage(tester, size: const Size(600, 900), textScale: 1.5);
    expect(tester.takeException(), isNull);

    await pumpPage(
      tester,
      size: const Size(600, 900),
      textScale: 1.5,
      locale: const Locale('hi'),
    );
    expect(tester.takeException(), isNull);
  });

  for (final size in [const Size(390, 844), const Size(320, 568)]) {
    testWidgets('scrolls to the last tile at text scale 2.0 on '
        '${size.width.toInt()} wide', (tester) async {
      await pumpPage(tester, size: size, textScale: 2);
      expect(tester.takeException(), isNull);

      await tester.scrollUntilVisible(
        find.byType(DayDetailSlotTile).last,
        200,
        scrollable: find.byType(Scrollable).first,
      );

      expect(find.byType(DayDetailSlotTile).last, findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('grows the toolbar with the text scale', (tester) async {
    await pumpPage(tester);
    final normal = tester.getSize(find.byType(AppBar)).height;
    expect(normal, kToolbarHeight);

    await pumpPage(tester, textScale: 2);
    final large = tester.getSize(find.byType(AppBar)).height;
    expect(large, greaterThan(normal));
    final bar = tester.getRect(find.byType(AppBar));
    expect(
      bar.contains(
        tester.getBottomLeft(find.text('Pune')) - const Offset(0, 1),
      ),
      isTrue,
    );
  });

  testWidgets('renders in the dark theme and with animations off', (
    tester,
  ) async {
    await pumpPage(tester, theme: AppTheme.dark(), disableAnimations: true);

    expect(find.byType(DayDetailSlotTile), findsNWidgets(4));
    expect(tester.takeException(), isNull);
  });

  testWidgets('exposes the summary and each tile as one merged label', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    await pumpPage(tester);

    expect(
      find.bySemanticsLabel(RegExp('^Tuesday, December 1, ')),
      findsOneWidget,
    );
    expect(find.bySemanticsLabel(RegExp(r'^\d\d:\d\d, ')), findsNWidgets(4));
    handle.dispose();
  });
}
