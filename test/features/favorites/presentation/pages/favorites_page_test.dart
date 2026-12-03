import 'dart:async';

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
import 'package:weather_app/core/utils/units.dart';
import 'package:weather_app/core/widgets/app_loader.dart';
import 'package:weather_app/core/widgets/empty_state_view.dart';
import 'package:weather_app/features/favorites/domain/entities/favorite_city.dart';
import 'package:weather_app/features/favorites/presentation/cubit/favorite_item.dart';
import 'package:weather_app/features/favorites/presentation/cubit/favorites_cubit.dart';
import 'package:weather_app/features/favorites/presentation/cubit/favorites_state.dart';
import 'package:weather_app/features/favorites/presentation/pages/favorites_page.dart';
import 'package:weather_app/features/favorites/presentation/widgets/favorite_city_tile.dart';
import 'package:weather_app/features/settings/domain/entities/app_settings.dart';
import 'package:weather_app/features/settings/presentation/cubit/app_settings_cubit.dart';

import '../../../../helpers/app_settings_cubit_helper.dart';
import '../../../../helpers/favorites_fixtures.dart';
import '../../../../helpers/pump_app.dart';
import '../../../../helpers/search_fixtures.dart';
import '../../../../helpers/weather_fixtures.dart';

class _MockFavoritesCubit extends MockCubit<FavoritesState>
    implements FavoritesCubit;

class _MockStackRouter extends Mock implements StackRouter;

void main() {
  final now = DateTime.utc(2026, 12, 3, 6);
  final a = favorite(pune);
  final b = favorite(mumbai, sortOrder: 1);
  final c = favorite(london, sortOrder: 2);

  late _MockFavoritesCubit cubit;
  late _MockStackRouter router;
  late StreamController<FavoritesState> states;
  late AppSettingsCubit settings;

  FavoriteItem item(FavoriteCity f) => FavoriteItem(
    favorite: f,
    weather: bundle().copyWith(city: f.city, fetchedAt: now),
  );

  FavoritesState loaded(
    List<FavoriteCity> list, {
    FavoritesNotice? notice,
    bool isRefreshing = false,
  }) => FavoritesState.loaded(
    items: [for (final f in list) item(f)],
    now: now,
    notice: notice,
    isRefreshing: isRefreshing,
  );

  setUpAll(() {
    registerFallbackValue(SearchRoute());
    registerFallbackValue(a);
  });

  setUp(() {
    cubit = _MockFavoritesCubit();
    router = _MockStackRouter();
    // Sync, like the cubit's own emit inside onDismissed: a Dismissible must
    // leave the tree in the frame it was dismissed.
    states = StreamController<FavoritesState>.broadcast(sync: true);
    settings = testAppSettingsCubit();
    when(() => router.push(any())).thenAnswer((_) async => null);
    when(() => cubit.start()).thenReturn(null);
    when(() => cubit.refreshAll()).thenAnswer((_) async {});
    when(() => cubit.cacheReloaded()).thenAnswer((_) async {});
    when(() => cubit.undoRemove(any())).thenAnswer((_) async {});
    when(() => cubit.reorder(any(), any())).thenAnswer((_) async {});
    when(() => cubit.remove(any())).thenAnswer((_) async {});
    getIt.registerFactory<FavoritesCubit>(() => cubit);
  });

  // very_good test runs every file in one isolate, so getIt must be empty
  // again for the next file.
  tearDown(() async {
    await states.close();
    await settings.close();
    await getIt.reset();
  });

  Future<void> pumpPage(
    WidgetTester tester, {
    FavoritesState? state,
    Size size = const Size(390, 844),
    Locale locale = const Locale('en'),
    double textScale = 1,
    ThemeData? theme,
    bool disableAnimations = true,
  }) async {
    whenListen(
      cubit,
      states.stream,
      initialState: state ?? const FavoritesState.loading(),
    );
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
          child: const FavoritesPage(),
        ),
      ),
      locale: locale,
      textScale: textScale,
      theme: theme,
      disableAnimations: disableAnimations,
    );
    await tester.pump();
  }

  Future<void> emit(WidgetTester tester, FavoritesState state) async {
    states.add(state);
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
  }

  group('opening', () {
    testWidgets('calls start when it is created', (tester) async {
      await pumpPage(tester);

      verify(() => cubit.start()).called(1);
    });

    testWidgets('shows the header without a counter and three skeleton tiles '
        'while loading', (tester) async {
      final handle = tester.ensureSemantics();
      await pumpPage(tester);

      expect(find.text('Favourites'), findsOneWidget);
      expect(find.textContaining('of 10'), findsNothing);
      expect(find.byType(AppLoader), findsWidgets);
      expect(find.byType(FavoriteCityTile), findsNWidgets(3));
      expect(find.bySemanticsLabel('Loading'), findsOneWidget);
      handle.dispose();
    });
  });

  group('empty', () {
    testWidgets('shows the empty state with "0 of 10" and no search action', (
      tester,
    ) async {
      await pumpPage(tester, state: loaded([]));

      expect(find.byType(EmptyStateView), findsOneWidget);
      expect(find.text('No favourite cities yet'), findsOneWidget);
      expect(
        find.text('Save cities to check their weather at a glance.'),
        findsOneWidget,
      );
      expect(find.text('0 of 10'), findsOneWidget);
      expect(find.byTooltip('Search for a city'), findsNothing);
      expect(find.byType(RefreshIndicator), findsNothing);
    });

    testWidgets('opens browse search from "Search a city"', (tester) async {
      await pumpPage(tester, state: loaded([]));

      await tester.tap(find.text('Search a city'));
      await tester.pump();

      verify(() => router.push(any(that: isA<SearchRoute>()))).called(1);
    });
  });

  group('list', () {
    testWidgets('lists tiles in state order with the counter', (tester) async {
      await pumpPage(tester, state: loaded([b, a, c]));

      final names = tester
          .widgetList<FavoriteCityTile>(find.byType(FavoriteCityTile))
          .map((t) => t.city.name);
      expect(names, ['Mumbai', 'Pune', 'London']);
      expect(find.text('3 of 10'), findsOneWidget);
    });

    testWidgets('follows the state when it changes', (tester) async {
      await pumpPage(tester, state: loaded([a]));

      await emit(tester, loaded([a, b]));

      expect(find.byType(FavoriteCityTile), findsNWidgets(2));
      expect(find.text('2 of 10'), findsOneWidget);
    });

    testWidgets('opens search from the app bar action', (tester) async {
      await pumpPage(tester, state: loaded([a]));

      await tester.tap(find.byTooltip('Search for a city'));
      await tester.pump();

      verify(() => router.push(any(that: isA<SearchRoute>()))).called(1);
    });

    testWidgets('has no search action while loading', (tester) async {
      await pumpPage(tester);

      expect(find.byTooltip('Search for a city'), findsNothing);
    });

    testWidgets('shows °F when the user chose imperial units', (tester) async {
      settings.emit(AppSettings.defaults.copyWith(units: Units.imperial));
      await pumpPage(tester, state: loaded([a]));

      // The placeholder bundle is 28 °C.
      expect(find.text('82°'), findsOneWidget);
    });

    testWidgets('opens City weather for a tapped tile, then reloads the '
        'cache', (tester) async {
      final pushed = Completer<Object?>();
      when(() => router.push(any())).thenAnswer((_) => pushed.future);
      await pumpPage(tester, state: loaded([a]));

      await tester.tap(find.byType(FavoriteCityTile));
      await tester.pump();

      verify(() => router.push(any(that: isA<CityWeatherRoute>()))).called(1);
      verifyNever(() => cubit.cacheReloaded());

      pushed.complete(null);
      await tester.pump();

      verify(() => cubit.cacheReloaded()).called(1);
    });

    testWidgets('refreshes on pull and ends the indicator when the future '
        'completes', (tester) async {
      final refreshing = Completer<void>();
      when(() => cubit.refreshAll()).thenAnswer((_) => refreshing.future);
      await pumpPage(tester, state: loaded([a, b]));

      await tester.fling(
        find.byType(FavoriteCityTile).first,
        const Offset(0, 300),
        1000,
      );
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));

      verify(() => cubit.refreshAll()).called(1);
      expect(find.byType(RefreshProgressIndicator), findsOneWidget);

      refreshing.complete();
      await tester.pumpAndSettle();

      expect(find.byType(RefreshProgressIndicator), findsNothing);
    });
  });

  group('gestures', () {
    testWidgets('removes on an end-to-start swipe', (tester) async {
      when(() => cubit.remove(any())).thenAnswer((_) async {
        states.add(loaded([b]));
      });
      // With animations on, onDismissed fires a frame before the Dismissible
      // is rebuilt, as on a device.
      await pumpPage(tester, state: loaded([a, b]), disableAnimations: false);

      await tester.drag(
        find.byType(FavoriteCityTile).first,
        const Offset(-500, 0),
      );
      await tester.pump();
      expect(find.text('Remove'), findsOneWidget);
      await tester.pump(const Duration(milliseconds: 300));
      await tester.pump(const Duration(milliseconds: 300));
      await tester.pump(const Duration(milliseconds: 300));

      verify(() => cubit.remove(a)).called(1);
      expect(find.byType(FavoriteCityTile), findsOneWidget);
    });

    testWidgets('shows the danger background while swiping', (tester) async {
      await pumpPage(tester, state: loaded([a, b]));

      final gesture = await tester.startGesture(
        tester.getCenter(find.byType(FavoriteCityTile).first),
      );
      await gesture.moveBy(const Offset(-40, 0));
      await tester.pump();
      await gesture.moveBy(const Offset(-100, 0));
      await tester.pump();

      expect(
        find.byWidgetPredicate(
          (w) =>
              w is DecoratedBox &&
              w.decoration is BoxDecoration &&
              (w.decoration as BoxDecoration).color ==
                  AppTheme.light().colorScheme.error,
        ),
        findsOneWidget,
      );
      await gesture.up();
      await tester.pumpAndSettle();
    });

    testWidgets('ignores a start-to-end swipe', (tester) async {
      await pumpPage(tester, state: loaded([a, b]));

      await tester.drag(
        find.byType(FavoriteCityTile).first,
        const Offset(500, 0),
      );
      await tester.pumpAndSettle();

      verifyNever(() => cubit.remove(any()));
      expect(find.byType(FavoriteCityTile), findsNWidgets(2));
    });

    testWidgets('reorders when a tile is dragged by its handle', (
      tester,
    ) async {
      await pumpPage(tester, state: loaded([a, b]));

      final gesture = await tester.startGesture(
        tester.getCenter(find.byIcon(Icons.drag_indicator_rounded).first),
      );
      await tester.pump(const Duration(milliseconds: 100));
      for (var i = 0; i < 12; i++) {
        await gesture.moveBy(const Offset(0, 12));
        await tester.pump(const Duration(milliseconds: 16));
      }
      await gesture.up();
      await tester.pumpAndSettle();

      verify(() => cubit.reorder(0, 1)).called(1);
    });
  });

  group('notices', () {
    testWidgets('shows "Mumbai removed" with Undo, which calls undoRemove', (
      tester,
    ) async {
      await pumpPage(tester, state: loaded([a]));

      await emit(tester, loaded([a], notice: FavoritesNotice.removed(b)));

      expect(find.text('Mumbai removed'), findsOneWidget);
      await tester.tap(find.text('Undo'));
      await tester.pump();

      verify(() => cubit.undoRemove(b)).called(1);
    });

    testWidgets('shows the offline snackbar', (tester) async {
      await pumpPage(tester, state: loaded([a]));

      await emit(tester, loaded([a], notice: const FavoritesNotice.offline()));

      expect(find.text('No connection. Showing saved weather'), findsOneWidget);
    });

    testWidgets('shows the limit snackbar', (tester) async {
      await pumpPage(tester, state: loaded([a]));

      await emit(
        tester,
        loaded([a], notice: const FavoritesNotice.limitReached()),
      );

      expect(find.text('You can save up to 10 cities'), findsOneWidget);
    });

    testWidgets('shows "Something went wrong" for a failed notice', (
      tester,
    ) async {
      await pumpPage(tester, state: loaded([a]));

      await emit(
        tester,
        loaded([a], notice: const FavoritesNotice.failed(Failure.cache())),
      );

      expect(find.text('Something went wrong'), findsOneWidget);
    });

    testWidgets('shows each notice once', (tester) async {
      await pumpPage(tester, state: loaded([a]));
      const notice = FavoritesNotice.offline();

      await emit(tester, loaded([a], notice: notice));
      await emit(tester, loaded([a, b], notice: notice));

      expect(find.text('No connection. Showing saved weather'), findsOneWidget);
      verifyNever(() => cubit.undoRemove(any()));
    });
  });

  group('layout', () {
    testWidgets('uses 16 padding at 390 wide', (tester) async {
      await pumpPage(tester, state: loaded([a]));

      expect(tester.getTopLeft(find.byType(FavoriteCityTile)).dx, 16);
    });

    for (final width in [700.0, 1194.0]) {
      testWidgets('centres a column of at most 640 at ${width.toInt()} wide', (
        tester,
      ) async {
        await pumpPage(tester, state: loaded([a]), size: Size(width, 900));

        final tile = tester.getRect(find.byType(FavoriteCityTile));
        expect(tile.width, lessThanOrEqualTo(640));
        expect(tile.left, closeTo((width - tile.width) / 2, 1));
      });
    }

    for (final size in [const Size(390, 844), const Size(320, 568)]) {
      testWidgets('does not overflow at text scale 2.0 on ${size.width}', (
        tester,
      ) async {
        await pumpPage(tester, state: loaded([a, b]), size: size, textScale: 2);
        expect(tester.takeException(), isNull);

        await emit(tester, loaded([]));
        expect(tester.takeException(), isNull);
      });
    }

    testWidgets('renders in the dark theme', (tester) async {
      await pumpPage(tester, state: loaded([a]), theme: AppTheme.dark());

      expect(find.byType(FavoriteCityTile), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('shows Hindi copy', (tester) async {
      await pumpPage(tester, state: loaded([]), locale: const Locale('hi'));

      expect(find.text('अभी कोई पसंदीदा शहर नहीं'), findsOneWidget);
    });
  });
}
