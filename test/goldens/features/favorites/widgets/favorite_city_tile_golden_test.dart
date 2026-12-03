import 'dart:async';

import 'package:alchemist/alchemist.dart';
import 'package:flutter/material.dart';
import 'package:weather_app/app/theme/app_theme.dart';
import 'package:weather_app/app/theme/tokens/app_spacing.dart';
import 'package:weather_app/core/utils/units.dart';
import 'package:weather_app/features/favorites/presentation/cubit/favorite_tile_status.dart';
import 'package:weather_app/features/favorites/presentation/widgets/favorite_city_tile.dart';
import 'package:weather_app/features/location/domain/entities/city.dart';
import 'package:weather_app/features/weather/domain/entities/weather_bundle.dart';

import '../../../../helpers/favorites_fixtures.dart';
import '../../../../helpers/golden_frame.dart';
import '../../../../helpers/weather_fixtures.dart';

// goldenTest only registers a test; main stays synchronous because the
// very_good test bundle calls it inside a synchronous group.
void main() {
  final now = DateTime.utc(2026, 12, 3, 6);
  const sydney = City(
    name: 'Sydney',
    country: 'AU',
    lat: -33.8688,
    lon: 151.2093,
  );

  WeatherBundle weather({
    int code = 501,
    bool isDay = true,
    DateTime? fetchedAt,
  }) => bundle().copyWith(
    city: mumbai,
    current: currentWeather(code: code, isDay: isDay, temp: 26.4),
    fetchedAt: fetchedAt ?? now,
  );

  Widget frame(
    ThemeData theme,
    Widget child, {
    required double scale,
    required double height,
  }) => GoldenFrame(
    theme: theme,
    size: Size(GoldenDevice.phone.width, height),
    textScale: scale,
    child: Scaffold(
      // Reduced motion keeps the loading bones still, so the image is stable.
      body: Builder(
        builder: (context) => MediaQuery(
          data: MediaQuery.of(context).copyWith(disableAnimations: true),
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.s4),
            child: ReorderableListView(
              physics: const NeverScrollableScrollPhysics(),
              buildDefaultDragHandles: false,
              onReorderItem: (_, _) {},
              children: [child],
            ),
          ),
        ),
      ),
    ),
  );

  Widget tile({
    required City city,
    required WeatherBundle? weatherBundle,
    required FavoriteTileStatus status,
  }) => FavoriteCityTile(
    key: const ValueKey('tile'),
    city: city,
    weather: weatherBundle,
    units: Units.metric,
    now: now,
    status: status,
    index: 0,
    onTap: () {},
    onRemove: () {},
  );

  for (final (name, theme) in [
    ('light', AppTheme.light()),
    ('dark', AppTheme.dark()),
  ]) {
    for (final (scale, height) in const [(1.0, 112.0), (2.0, 232.0)]) {
      unawaited(
        goldenTest(
          'FavoriteCityTile ($name, x$scale)',
          fileName: 'favorite_city_tile_$name${scale == 2 ? '_scale2' : ''}',
          builder: () => GoldenTestGroup(
            columns: 1,
            children: [
              GoldenTestScenario(
                name: 'fresh (rain)',
                child: frame(
                  theme,
                  tile(
                    city: mumbai,
                    weatherBundle: weather(),
                    status: FavoriteTileStatus.fresh,
                  ),
                  scale: scale,
                  height: height,
                ),
              ),
              GoldenTestScenario(
                name: 'clear night',
                child: frame(
                  theme,
                  tile(
                    city: mumbai,
                    weatherBundle: weather(code: 800, isDay: false),
                    status: FavoriteTileStatus.fresh,
                  ),
                  scale: scale,
                  height: height,
                ),
              ),
              GoldenTestScenario(
                name: 'stale',
                child: frame(
                  theme,
                  tile(
                    city: mumbai,
                    weatherBundle: weather(
                      fetchedAt: now.subtract(const Duration(minutes: 25)),
                    ),
                    status: FavoriteTileStatus.stale,
                  ),
                  scale: scale,
                  height: height,
                ),
              ),
              GoldenTestScenario(
                name: 'loading',
                child: frame(
                  theme,
                  tile(
                    city: sydney,
                    weatherBundle: null,
                    status: FavoriteTileStatus.loading,
                  ),
                  scale: scale,
                  height: height,
                ),
              ),
            ],
          ),
        ),
      );
    }
  }
}
