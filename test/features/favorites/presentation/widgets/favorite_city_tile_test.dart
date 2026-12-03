import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:weather_app/app/theme/app_theme.dart';
import 'package:weather_app/app/theme/extensions/condition_colors.dart';
import 'package:weather_app/core/utils/units.dart';
import 'package:weather_app/core/widgets/app_loader.dart';
import 'package:weather_app/features/favorites/presentation/cubit/favorite_tile_status.dart';
import 'package:weather_app/features/favorites/presentation/widgets/favorite_city_tile.dart';
import 'package:weather_app/features/location/domain/entities/city.dart';
import 'package:weather_app/features/weather/domain/entities/weather_bundle.dart';

import '../../../../helpers/favorites_fixtures.dart';
import '../../../../helpers/pump_app.dart';
import '../../../../helpers/weather_fixtures.dart';

void main() {
  final now = DateTime.utc(2026, 12, 3, 6);

  WeatherBundle weatherAt({
    int code = 501,
    bool isDay = true,
    double temp = 26.4,
    DateTime? fetchedAt,
    City city = mumbai,
  }) => bundle().copyWith(
    city: city,
    current: currentWeather(code: code, isDay: isDay, temp: temp),
    fetchedAt: fetchedAt ?? now,
  );

  Widget tile({
    City city = mumbai,
    WeatherBundle? weather,
    Units units = Units.metric,
    FavoriteTileStatus status = FavoriteTileStatus.fresh,
    VoidCallback? onTap,
    VoidCallback? onRemove,
  }) => ReorderableListView(
    buildDefaultDragHandles: false,
    onReorderItem: (_, _) {},
    children: [
      FavoriteCityTile(
        key: const ValueKey('tile'),
        city: city,
        weather: weather,
        units: units,
        now: now,
        status: status,
        index: 0,
        onTap: onTap ?? () {},
        onRemove: onRemove ?? () {},
      ),
    ],
  );

  Finder wellWith(Color color) => find.byWidgetPredicate(
    (w) =>
        w is DecoratedBox &&
        w.decoration is BoxDecoration &&
        (w.decoration as BoxDecoration).color == color,
  );

  testWidgets('shows the name, "IN · Rain", the rain icon and "26°"', (
    tester,
  ) async {
    await tester.pumpApp(tile(weather: weatherAt()));

    expect(find.text('Mumbai'), findsOneWidget);
    expect(find.text('IN · Rain'), findsOneWidget);
    expect(find.text('26°'), findsOneWidget);
    expect(find.byType(SvgPicture), findsOneWidget);
  });

  testWidgets('fills the well with the condition container tint', (
    tester,
  ) async {
    await tester.pumpApp(tile(weather: weatherAt()));

    final tint = AppTheme.light().extension<ConditionColors>()!.rain.container;
    expect(wellWith(tint), findsOneWidget);
  });

  testWidgets('shows the clear-night tint at night', (tester) async {
    await tester.pumpApp(tile(weather: weatherAt(code: 800, isDay: false)));

    final tint = AppTheme.light()
        .extension<ConditionColors>()!
        .clearNight
        .container;
    expect(wellWith(tint), findsOneWidget);
  });

  testWidgets('shows °F values when units are imperial', (tester) async {
    await tester.pumpApp(tile(weather: weatherAt(), units: Units.imperial));

    expect(find.text('80°'), findsOneWidget);
  });

  testWidgets('shows "Saved 25 min ago" in warning when stale', (tester) async {
    await tester.pumpApp(
      tile(
        weather: weatherAt(
          fetchedAt: now.subtract(const Duration(minutes: 25)),
        ),
        status: FavoriteTileStatus.stale,
      ),
    );

    expect(find.text('Saved 25 min ago'), findsOneWidget);
    expect(find.text('IN · Rain'), findsNothing);
    expect(find.byIcon(Icons.schedule_rounded), findsOneWidget);
  });

  testWidgets('shows "Couldn\'t refresh · saved 3 h ago" when the refresh '
      'failed', (tester) async {
    await tester.pumpApp(
      tile(
        weather: weatherAt(fetchedAt: now.subtract(const Duration(hours: 3))),
        status: FavoriteTileStatus.refreshFailed,
      ),
    );

    expect(find.text("Couldn't refresh · saved 3 h ago"), findsOneWidget);
  });

  testWidgets('shows bones and an empty well while loading, and keeps the '
      'name', (tester) async {
    await tester.pumpApp(
      tile(city: sydneyLike, status: FavoriteTileStatus.loading),
      disableAnimations: true,
    );

    expect(find.text('Sydney'), findsOneWidget);
    expect(find.byType(AppLoader), findsNWidgets(2));
    expect(find.byType(SvgPicture), findsNothing);
  });

  testWidgets('shows "Couldn\'t load weather", an empty surface-2 well and no '
      'temperature when unavailable', (tester) async {
    await tester.pumpApp(tile(status: FavoriteTileStatus.unavailable));

    expect(find.text("Couldn't load weather"), findsOneWidget);
    expect(find.textContaining('°'), findsNothing);
    expect(find.byType(SvgPicture), findsNothing);
    expect(
      wellWith(AppTheme.light().colorScheme.surfaceContainer),
      findsOneWidget,
    );
  });

  testWidgets('reads one merged label per status', (tester) async {
    final handle = tester.ensureSemantics();
    Future<void> expectLabel(Widget widget, String label) async {
      await tester.pumpApp(widget, disableAnimations: true);
      expect(find.bySemanticsLabel(label), findsOneWidget);
    }

    await expectLabel(
      tile(weather: weatherAt()),
      'Mumbai, IN, 26 degrees, Rain',
    );
    await expectLabel(
      tile(
        weather: weatherAt(
          fetchedAt: now.subtract(const Duration(minutes: 25)),
        ),
        status: FavoriteTileStatus.stale,
      ),
      'Mumbai, IN, 26 degrees, Rain, Saved 25 min ago',
    );
    await expectLabel(
      tile(
        weather: weatherAt(fetchedAt: now.subtract(const Duration(hours: 3))),
        status: FavoriteTileStatus.refreshFailed,
      ),
      "Mumbai, IN, 26 degrees, Rain, Couldn't refresh · saved 3 h ago",
    );
    await expectLabel(
      tile(city: sydneyLike, status: FavoriteTileStatus.loading),
      'Sydney, loading weather',
    );
    await expectLabel(
      tile(status: FavoriteTileStatus.unavailable),
      "Mumbai, Couldn't load weather",
    );
    handle.dispose();
  });

  testWidgets('calls onTap when tapped', (tester) async {
    var taps = 0;
    await tester.pumpApp(tile(weather: weatherAt(), onTap: () => taps++));

    await tester.tap(find.text('Mumbai'));

    expect(taps, 1);
  });

  testWidgets('calls onRemove from the Remove semantics action', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    var removed = 0;
    await tester.pumpApp(tile(weather: weatherAt(), onRemove: () => removed++));

    tester.semantics.performAction(
      find.semantics.byLabel(RegExp('^Mumbai, IN')),
      SemanticsAction.customAction,
      args: CustomSemanticsAction.getIdentifier(
        const CustomSemanticsAction(label: 'Remove'),
      ),
    );

    expect(removed, 1);
    handle.dispose();
  });

  testWidgets('labels the handle "Reorder Mumbai" with a 48 hit area', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    await tester.pumpApp(tile(weather: weatherAt()));

    expect(find.bySemanticsLabel('Reorder Mumbai'), findsOneWidget);
    final size = tester.getSize(find.byIcon(Icons.drag_indicator_rounded));
    final hit = tester.getSize(
      find
          .ancestor(
            of: find.byIcon(Icons.drag_indicator_rounded),
            matching: find.byType(SizedBox),
          )
          .first,
    );
    expect(size.width, lessThanOrEqualTo(hit.width));
    expect(hit, const Size.square(48));
    handle.dispose();
  });

  testWidgets('puts the temperature under the well from text scale 1.6', (
    tester,
  ) async {
    await tester.pumpApp(tile(weather: weatherAt()), textScale: 1.6);

    expect(
      tester.getTopLeft(find.text('26°')).dy,
      greaterThanOrEqualTo(tester.getBottomLeft(find.byType(SvgPicture)).dy),
    );
  });

  testWidgets('keeps the temperature beside the well below text scale 1.6', (
    tester,
  ) async {
    await tester.pumpApp(tile(weather: weatherAt()), textScale: 1.3);

    expect(
      tester.getTopLeft(find.text('26°')).dx,
      greaterThan(tester.getTopRight(find.byType(SvgPicture)).dx),
    );
  });

  testWidgets('does not overflow at text scale 2.0 on 320 wide', (
    tester,
  ) async {
    tester.view
      ..physicalSize = const Size(320, 568)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await tester.pumpApp(
      tile(
        city: const City(
          name: 'Thiruvananthapuram Municipal Corporation',
          country: 'IN',
          lat: 8.5,
          lon: 76.9,
        ),
        weather: weatherAt(fetchedAt: now.subtract(const Duration(hours: 3))),
        status: FavoriteTileStatus.refreshFailed,
      ),
      textScale: 2,
    );

    expect(tester.takeException(), isNull);
  });

  testWidgets('renders in the dark theme', (tester) async {
    await tester.pumpApp(tile(weather: weatherAt()), theme: AppTheme.dark());

    final tint = AppTheme.dark().extension<ConditionColors>()!.rain.container;
    expect(wellWith(tint), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('shows Hindi copy', (tester) async {
    final handle = tester.ensureSemantics();
    await tester.pumpApp(
      tile(
        weather: weatherAt(
          fetchedAt: now.subtract(const Duration(minutes: 25)),
        ),
        status: FavoriteTileStatus.stale,
      ),
      locale: const Locale('hi'),
    );

    expect(find.text('25 मिनट पहले सहेजा गया'), findsOneWidget);
    expect(find.bySemanticsLabel('Mumbai का क्रम बदलें'), findsOneWidget);
    handle.dispose();
  });
}

const sydneyLike = City(
  name: 'Sydney',
  country: 'AU',
  lat: -33.8688,
  lon: 151.2093,
);
