import 'package:auto_route/auto_route.dart';
import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:weather_app/app/router/app_router.gr.dart';
import 'package:weather_app/app/theme/app_theme.dart';
import 'package:weather_app/core/di/injection.dart';
import 'package:weather_app/core/error/failures.dart';
import 'package:weather_app/features/connectivity/presentation/cubit/connectivity_state.dart';
import 'package:weather_app/features/favorites/domain/entities/favorite_city.dart';
import 'package:weather_app/features/favorites/presentation/cubit/favorite_item.dart';
import 'package:weather_app/features/favorites/presentation/cubit/favorites_cubit.dart';
import 'package:weather_app/features/favorites/presentation/cubit/favorites_state.dart';
import 'package:weather_app/features/favorites/presentation/pages/favorites_page.dart';
import 'package:weather_app/features/location/domain/entities/city.dart';
import 'package:weather_app/features/settings/presentation/cubit/app_settings_cubit.dart';

import '../helpers/a11y.dart';
import '../helpers/app_settings_cubit_helper.dart';
import '../helpers/favorites_fixtures.dart';
import '../helpers/pump_app.dart';
import '../helpers/weather_fixtures.dart';

class _MockFavoritesCubit extends MockCubit<FavoritesState>
    implements FavoritesCubit;

class _MockStackRouter extends Mock implements StackRouter;

void main() {
  final now = DateTime.utc(2026, 12, 3, 6);

  late _MockFavoritesCubit cubit;
  late AppSettingsCubit settings;

  setUpAll(() {
    registerFallbackValue(SearchRoute());
    registerFallbackValue(favorite(pune));
  });

  setUp(() {
    cubit = _MockFavoritesCubit();
    settings = testAppSettingsCubit();
    when(() => cubit.start()).thenReturn(null);
    when(() => cubit.refreshAll()).thenAnswer((_) async {});
    getIt.registerFactory<FavoritesCubit>(() => cubit);
  });

  tearDown(() async {
    await settings.close();
    await getIt.reset();
  });

  FavoriteItem item(FavoriteCity f, {bool stale = false, Failure? failure}) =>
      FavoriteItem(
        favorite: f,
        weather: bundle().copyWith(
          city: f.city,
          fetchedAt: now,
          isStale: stale,
        ),
        refreshFailure: failure,
      );

  List<FavoriteCity> saved(int count) => [
    for (var i = 0; i < count; i++)
      favorite(
        City(
          name: 'City $i',
          country: 'IN',
          lat: 10 + i.toDouble(),
          lon: 70 + i.toDouble(),
        ),
        sortOrder: i,
      ),
  ];

  Future<void> pumpFavorites(
    WidgetTester tester, {
    required FavoritesState state,
    required ThemeData theme,
    required Size size,
    ConnectivityState? connectivity,
  }) async {
    whenListen(
      cubit,
      const Stream<FavoritesState>.empty(),
      initialState: state,
    );
    setSurface(tester, size);
    await tester.pumpApp(
      BlocProvider<AppSettingsCubit>.value(
        value: settings,
        child: StackRouterScope(
          controller: _MockStackRouter(),
          stateHash: 0,
          child: const FavoritesPage(),
        ),
      ),
      theme: theme,
      connectivity: connectivity,
    );
    await tester.pumpAndSettle();
  }

  final states = <String, ({FavoritesState state, ConnectivityState? net})>{
    'a list of two': (
      state: FavoritesState.loaded(
        items: [item(favorite(pune)), item(favorite(mumbai, sortOrder: 1))],
        now: now,
      ),
      net: null,
    ),
    'a full list of ten': (
      state: FavoritesState.loaded(
        items: [for (final f in saved(10)) item(f)],
        now: now,
      ),
      net: null,
    ),
    'an empty list': (
      state: FavoritesState.loaded(items: const [], now: now),
      net: null,
    ),
    'a stale list offline': (
      state: FavoritesState.loaded(
        items: [
          item(favorite(pune), stale: true),
          item(favorite(mumbai, sortOrder: 1), failure: const Failure.server()),
        ],
        now: now,
      ),
      net: const ConnectivityState.offline(),
    ),
  };

  group('Favourites accessibility', () {
    for (final theme in {
      'light': AppTheme.light,
      'dark': AppTheme.dark,
    }.entries) {
      for (final size in [phone, tablet]) {
        for (final entry in states.entries) {
          testWidgets('${entry.key} meets the tap target, label and contrast '
              'guidelines (${theme.key}, ${size.width})', (tester) async {
            await pumpFavorites(
              tester,
              state: entry.value.state,
              theme: theme.value(),
              size: size,
              connectivity: entry.value.net,
            );

            await expectAccessible(tester);
          });
        }
      }
    }
  });
}
