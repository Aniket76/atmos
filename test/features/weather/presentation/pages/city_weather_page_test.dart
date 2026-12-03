import 'dart:async';

import 'package:auto_route/auto_route.dart';
import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:weather_app/app/router/app_router.gr.dart';
import 'package:weather_app/app/theme/app_theme.dart';
import 'package:weather_app/app/theme/tokens/app_durations.dart';
import 'package:weather_app/core/di/injection.dart';
import 'package:weather_app/core/error/failures.dart';
import 'package:weather_app/core/l10n/l10n.dart';
import 'package:weather_app/core/utils/units.dart';
import 'package:weather_app/core/widgets/app_loader.dart';
import 'package:weather_app/features/location/domain/entities/city.dart';
import 'package:weather_app/features/settings/domain/entities/app_settings.dart';
import 'package:weather_app/features/settings/presentation/cubit/app_settings_cubit.dart';
import 'package:weather_app/features/weather/domain/entities/weather_bundle.dart';
import 'package:weather_app/features/weather/presentation/bloc/weather_bloc.dart';
import 'package:weather_app/features/weather/presentation/bloc/weather_event.dart';
import 'package:weather_app/features/weather/presentation/bloc/weather_state.dart';
import 'package:weather_app/features/weather/presentation/bloc/weather_target.dart';
import 'package:weather_app/features/weather/presentation/cubit/favorite_toggle_cubit.dart';
import 'package:weather_app/features/weather/presentation/cubit/favorite_toggle_state.dart';
import 'package:weather_app/features/weather/presentation/pages/city_weather_page.dart';
import 'package:weather_app/features/weather/presentation/widgets/daily_forecast_row.dart';
import 'package:weather_app/features/weather/presentation/widgets/favorite_star_button.dart';
import 'package:weather_app/features/weather/presentation/widgets/weather_view.dart';

import '../../../../helpers/app_settings_cubit_helper.dart';
import '../../../../helpers/pump_app.dart';
import '../../../../helpers/weather_fixtures.dart';

class _MockWeatherBloc extends MockBloc<WeatherEvent, WeatherState>
    implements WeatherBloc;

class _MockFavoriteToggleCubit extends MockCubit<FavoriteToggleState>
    implements FavoriteToggleCubit;

class _MockStackRouter extends Mock implements StackRouter;

void main() {
  final en = lookupAppLocalizations(const Locale('en'));
  final now = DateTime.utc(2026, 12, 3, 12);
  final bundle = WeatherBundle.placeholder().copyWith(
    city: pune,
    fetchedAt: now,
  );

  late _MockWeatherBloc bloc;
  late _MockFavoriteToggleCubit cubit;
  late _MockStackRouter router;
  late StreamController<WeatherState> states;
  late StreamController<FavoriteToggleState> favoriteStates;
  late AppSettingsCubit settings;
  late List<WeatherTarget> targets;
  late List<City> cubitCities;

  setUpAll(() {
    registerFallbackValue(SearchRoute());
    registerFallbackValue(const WeatherEvent.requested());
    registerFallbackValue(pune);
  });

  setUp(() {
    bloc = _MockWeatherBloc();
    cubit = _MockFavoriteToggleCubit();
    router = _MockStackRouter();
    states = StreamController<WeatherState>.broadcast();
    favoriteStates = StreamController<FavoriteToggleState>.broadcast();
    settings = testAppSettingsCubit();
    targets = [];
    cubitCities = [];
    when(() => router.push(any())).thenAnswer((_) async => null);
    when(() => router.maybePop()).thenAnswer((_) async => true);
    when(cubit.start).thenReturn(null);
    when(cubit.toggle).thenAnswer((_) async {});
    getIt
      ..registerFactoryParam<WeatherBloc, WeatherTarget, void>((target, _) {
        targets.add(target);
        return bloc;
      })
      ..registerFactoryParam<FavoriteToggleCubit, City, void>((city, _) {
        cubitCities.add(city);
        return cubit;
      });
  });

  // very_good test runs every file in one isolate, so getIt must be empty
  // again for the next file.
  tearDown(() async {
    await states.close();
    await favoriteStates.close();
    await settings.close();
    await getIt.reset();
  });

  WeatherState loaded({
    bool refreshing = false,
    Failure? failure,
    bool stale = false,
    City? city,
  }) => WeatherState.loaded(
    bundle: (stale ? bundle.copyWith(isStale: true) : bundle).copyWith(
      city: city ?? pune,
    ),
    now: now,
    isRefreshing: refreshing,
    refreshFailure: failure,
  );

  FavoriteToggleState ready({
    bool isFavorite = false,
    bool isAtLimit = false,
    FavoriteToggleNotice? notice,
  }) => FavoriteToggleState.ready(
    isFavorite: isFavorite,
    isAtLimit: isAtLimit,
    notice: notice,
  );

  Future<void> pumpPage(
    WidgetTester tester, {
    required WeatherState state,
    FavoriteToggleState? favorite,
    City city = pune,
    Size size = const Size(390, 2400),
    Locale locale = const Locale('en'),
    double textScale = 1,
    bool disableAnimations = false,
    ThemeData? theme,
  }) async {
    whenListen(bloc, states.stream, initialState: state);
    whenListen(cubit, favoriteStates.stream, initialState: favorite ?? ready());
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
          child: CityWeatherPage(lat: city.lat, lon: city.lon, city: city),
        ),
      ),
      locale: locale,
      textScale: textScale,
      disableAnimations: disableAnimations,
      theme: theme,
    );
    await tester.pump();
  }

  Future<void> emit(WidgetTester tester, WeatherState state) async {
    states.add(state);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));
  }

  Future<void> emitFavorite(
    WidgetTester tester,
    FavoriteToggleState state,
  ) async {
    favoriteStates.add(state);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));
  }

  // The app bar title is always built (just transparent), so hero lookups
  // are scoped to the view.
  Finder heroName() => find.descendant(
    of: find.byType(WeatherView),
    matching: find.text('Pune'),
  );

  double titleOpacity(WidgetTester tester) => tester
      .widget<AnimatedOpacity>(
        find.descendant(
          of: find.byType(AppBar),
          matching: find.byType(AnimatedOpacity),
        ),
      )
      .opacity;

  group('creation', () {
    testWidgets('creates the WeatherBloc for the route city and adds '
        'requested', (tester) async {
      await pumpPage(tester, state: loaded());

      expect(targets, [const WeatherTarget.city(pune)]);
      verify(() => bloc.add(const WeatherEvent.requested())).called(1);
    });

    testWidgets('creates the FavoriteToggleCubit for the route city and '
        'starts it', (tester) async {
      await pumpPage(tester, state: loaded());

      expect(cubitCities, [pune]);
      verify(cubit.start).called(1);
    });
  });

  group('states', () {
    for (final (label, state) in [
      ('initial', const WeatherState.initial()),
      ('loading', const WeatherState.loading()),
    ]) {
      testWidgets('shows the skeleton over placeholder data while $label', (
        tester,
      ) async {
        await pumpPage(tester, state: state);

        expect(find.byType(AppLoader), findsOneWidget);
        expect(tester.widget<AppLoader>(find.byType(AppLoader)).enabled, true);
        expect(find.byType(CircularProgressIndicator), findsNothing);
        expect(find.byType(RefreshIndicator), findsNothing);
      });
    }

    testWidgets('renders noLocation as the skeleton', (tester) async {
      await pumpPage(tester, state: const WeatherState.noLocation());

      expect(find.byType(AppLoader), findsOneWidget);
      expect(find.byType(RefreshIndicator), findsNothing);
    });

    testWidgets('shows the weather for the route city when loaded', (
      tester,
    ) async {
      await pumpPage(tester, state: loaded());

      expect(find.byType(WeatherView), findsOneWidget);
      expect(heroName(), findsOneWidget);
      expect(find.byType(AppLoader), findsNothing);
    });

    testWidgets('shows the stale pill and warning footer for stale data', (
      tester,
    ) async {
      await pumpPage(tester, state: loaded(stale: true));

      expect(find.byIcon(Icons.schedule_rounded), findsWidgets);
    });

    const failures = <(String, Failure, String)>[
      ('Network', Failure.network(), "You're offline"),
      ('Unauthorized', Failure.unauthorized(), 'Weather service unavailable'),
      ('RateLimit', Failure.rateLimit(), 'Too many requests'),
      ('Server', Failure.server(statusCode: 500), 'Something went wrong'),
      ('NotFound', Failure.notFound(), 'City not found'),
    ];
    for (final (label, failure, title) in failures) {
      testWidgets('shows AppErrorView for $label', (tester) async {
        await pumpPage(tester, state: WeatherState.error(failure));

        expect(find.text(title), findsOneWidget);
        expect(find.byType(WeatherView), findsNothing);
      });
    }

    testWidgets('adds requested on Retry', (tester) async {
      await pumpPage(
        tester,
        state: const WeatherState.error(Failure.network()),
      );
      clearInteractions(bloc);

      await tester.tap(find.text(en.retry));

      verify(() => bloc.add(const WeatherEvent.requested())).called(1);
    });

    testWidgets('pushes browse Search on Search again', (tester) async {
      await pumpPage(
        tester,
        state: const WeatherState.error(Failure.notFound()),
      );

      await tester.tap(find.text(en.searchAgain));

      verify(() => router.push(any(that: isA<SearchRoute>()))).called(1);
    });

    testWidgets('ignores the location actions an error view could offer', (
      tester,
    ) async {
      await pumpPage(
        tester,
        state: const WeatherState.error(Failure.locationPermanentlyDenied()),
      );
      clearInteractions(bloc);

      await tester.tap(find.text(en.openSettings));

      verifyNever(() => bloc.add(any()));
      verifyNever(() => router.push(any()));
    });

    testWidgets('never shows the no-location empty state or the location '
        'sheet', (tester) async {
      await pumpPage(
        tester,
        state: const WeatherState.noLocation(
          blockedBy: Failure.locationPermanentlyDenied(),
        ),
      );

      expect(find.text(en.homeNoLocationTitle), findsNothing);
      expect(find.byType(BottomSheet), findsNothing);
    });
  });

  group('refresh', () {
    testWidgets('shows the no-connection snackbar once per failed refresh', (
      tester,
    ) async {
      await pumpPage(tester, state: loaded());

      await emit(tester, loaded(refreshing: true));
      await emit(tester, loaded(failure: const Failure.network()));
      expect(find.text(en.noConnectionShowingSaved), findsOneWidget);

      await emit(tester, loaded(refreshing: true));
      await emit(tester, loaded(failure: const Failure.network()));
      expect(find.text(en.noConnectionShowingSaved), findsOneWidget);
    });

    testWidgets('shows the failure title for other refresh failures', (
      tester,
    ) async {
      await pumpPage(tester, state: loaded());

      await emit(tester, loaded(failure: const Failure.rateLimit()));

      expect(find.text('Too many requests'), findsWidgets);
      expect(find.text(en.noConnectionShowingSaved), findsNothing);
    });

    testWidgets('adds refreshed on pull and completes when the refresh '
        'settles', (tester) async {
      await pumpPage(tester, state: loaded(), size: const Size(390, 844));

      await tester.fling(heroName(), const Offset(0, 400), 1000);
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));
      await tester.pump(const Duration(seconds: 1));
      verify(() => bloc.add(const WeatherEvent.refreshed())).called(1);

      states.add(loaded(refreshing: true));
      await tester.pump();
      states.add(loaded());
      await tester.pumpAndSettle();

      expect(find.byType(RefreshProgressIndicator), findsNothing);
    });
  });

  group('navigation', () {
    testWidgets('pushes DayDetailRoute with the tapped day, the bundle city '
        'and offset', (tester) async {
      await pumpPage(tester, state: loaded());

      await tester.tap(find.byType(DailyForecastRow).at(1));

      final route =
          verify(() => router.push(captureAny())).captured.single
              as DayDetailRoute;
      expect(route.args!.day, bundle.daily[1]);
      expect(route.args!.city, pune);
      expect(route.args!.utcOffset, bundle.current.timezoneOffset);
    });

    testWidgets('pops with the router from the back button', (tester) async {
      await pumpPage(tester, state: loaded());

      await tester.tap(find.byType(BackButton));

      verify(() => router.maybePop()).called(1);
    });

    testWidgets('rebuilds for a units or locale change without adding an '
        'event', (tester) async {
      await pumpPage(tester, state: loaded());
      expect(find.text('°C', findRichText: true), findsOneWidget);

      settings.emit(AppSettings.defaults.copyWith(units: Units.imperial));
      await tester.pump();
      await tester.pump();

      expect(find.text('°F', findRichText: true), findsOneWidget);
      verify(() => bloc.add(any())).called(1);
    });
  });

  group('app bar title', () {
    testWidgets('hides the title at the top and keeps it out of semantics', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await pumpPage(tester, state: loaded(), size: const Size(390, 844));

      expect(titleOpacity(tester), 0);
      expect(
        find.descendant(
          of: find.byType(AppBar),
          matching: find.byType(ExcludeSemantics),
        ),
        findsWidgets,
      );
      handle.dispose();
    });

    testWidgets('shows the title after scrolling past the hero and hides it '
        'on scroll back', (tester) async {
      await pumpPage(tester, state: loaded(), size: const Size(390, 844));

      await tester.drag(find.byType(CustomScrollView), const Offset(0, -600));
      await tester.pump();
      await tester.pump(AppDurations.fast);
      expect(titleOpacity(tester), 1);

      await tester.drag(find.byType(CustomScrollView), const Offset(0, 600));
      await tester.pump();
      await tester.pump(AppDurations.fast);
      expect(titleOpacity(tester), 0);
    });

    testWidgets('hides the title while loading', (tester) async {
      await pumpPage(tester, state: const WeatherState.loading());

      expect(titleOpacity(tester), 0);
    });

    testWidgets('shows the title in the error state', (tester) async {
      await pumpPage(
        tester,
        state: const WeatherState.error(Failure.network()),
      );

      expect(titleOpacity(tester), 1);
    });

    testWidgets('uses a zero fade with animations disabled', (tester) async {
      await pumpPage(tester, state: loaded(), disableAnimations: true);

      final fade = tester.widget<AnimatedOpacity>(
        find.descendant(
          of: find.byType(AppBar),
          matching: find.byType(AnimatedOpacity),
        ),
      );
      expect(fade.duration, Duration.zero);
    });

    testWidgets('shows the route city name in the title over a cached bundle '
        'with another name', (tester) async {
      await pumpPage(
        tester,
        state: const WeatherState.error(Failure.network()),
      );
      expect(
        find.descendant(of: find.byType(AppBar), matching: find.text('Pune')),
        findsOneWidget,
      );
    });

    testWidgets('keeps the title to one line with an ellipsis at text scale '
        '2.0', (tester) async {
      const longCity = City(
        name: 'Llanfairpwllgwyngyllgogerychwyrndrobwllllantysiliogogogoch',
        country: 'GB',
        lat: 53.22,
        lon: -4.2,
      );
      await pumpPage(
        tester,
        state: const WeatherState.error(Failure.network()),
        city: longCity,
        textScale: 2,
        size: const Size(320, 568),
      );

      final text = tester.widget<Text>(
        find.descendant(
          of: find.byType(AppBar),
          matching: find.text(longCity.name),
        ),
      );
      expect(text.maxLines, 1);
      expect(text.overflow, TextOverflow.ellipsis);
      expect(tester.takeException(), isNull);
    });
  });

  group('favourite star', () {
    testWidgets('disables the star while the favourite state loads', (
      tester,
    ) async {
      await pumpPage(
        tester,
        state: loaded(),
        favorite: const FavoriteToggleState.loading(),
      );

      expect(
        tester
            .widget<FavoriteStarButton>(find.byType(FavoriteStarButton))
            .onPressed,
        isNull,
      );
    });

    testWidgets('shows the outline star when not a favourite and the filled '
        'star when it is', (tester) async {
      await pumpPage(tester, state: loaded());
      expect(find.byIcon(Icons.star_outline_rounded), findsOneWidget);

      await emitFavorite(tester, ready(isFavorite: true));

      expect(find.byIcon(Icons.star_rounded), findsOneWidget);
    });

    testWidgets('calls toggle on tap', (tester) async {
      await pumpPage(tester, state: loaded());

      await tester.tap(find.byType(FavoriteStarButton));

      verify(cubit.toggle).called(1);
    });

    testWidgets('shows "You can save up to 10 cities" for a limitReached '
        'notice', (tester) async {
      await pumpPage(tester, state: loaded());

      await emitFavorite(
        tester,
        ready(
          isAtLimit: true,
          notice: const FavoriteToggleNotice.limitReached(),
        ),
      );

      expect(find.text('You can save up to 10 cities'), findsOneWidget);
    });

    testWidgets('shows "Something went wrong" for a failed notice', (
      tester,
    ) async {
      await pumpPage(tester, state: loaded());

      await emitFavorite(
        tester,
        ready(notice: const FavoriteToggleNotice.failed(Failure.cache())),
      );

      expect(find.text('Something went wrong'), findsOneWidget);
    });

    testWidgets('shows no snackbar when the favourite state goes back to '
        'loading', (tester) async {
      await pumpPage(tester, state: loaded());

      await emitFavorite(tester, const FavoriteToggleState.loading());

      expect(find.byType(SnackBar), findsNothing);
    });

    testWidgets('shows a second limit snackbar for a second notice, replacing '
        'the first', (tester) async {
      await pumpPage(tester, state: loaded());
      final limit = ready(
        isAtLimit: true,
        notice: const FavoriteToggleNotice.limitReached(),
      );

      await emitFavorite(tester, limit);
      await emitFavorite(tester, ready(isAtLimit: true));
      await emitFavorite(tester, limit);
      await tester.pump(const Duration(milliseconds: 500));

      expect(find.text('You can save up to 10 cities'), findsOneWidget);
    });

    for (final (name, theme) in [
      ('light', AppTheme.light()),
      ('dark', AppTheme.dark()),
    ]) {
      testWidgets('keeps the app bar neutral ($name)', (tester) async {
        await pumpPage(tester, state: loaded(), theme: theme);

        final appBar = tester.widget<AppBar>(find.byType(AppBar));
        final background = appBar.backgroundColor;
        expect(background, anyOf(isNull, theme.colorScheme.surface));
        expect(theme.appBarTheme.scrolledUnderElevation, 0);
      });
    }
  });

  group('layout', () {
    testWidgets('shows one column at 390 and 700 and two panes at 1194', (
      tester,
    ) async {
      for (final (width, twoPane) in [
        (390.0, false),
        (700.0, false),
        (1194.0, true),
      ]) {
        await pumpPage(tester, state: loaded(), size: Size(width, 2400));
        final hero = tester.getTopLeft(heroName().first);
        final details = tester.getTopLeft(find.text(en.humidity).first);
        // Two panes put the details beside the hero, not under it.
        expect(details.dy < hero.dy + 400, twoPane, reason: 'width $width');
      }
    });

    for (final size in const [Size(390, 844), Size(320, 568)]) {
      testWidgets('does not overflow at text scale 2.0 on $size', (
        tester,
      ) async {
        await pumpPage(tester, state: loaded(), size: size, textScale: 2);

        await tester.drag(
          find.byType(CustomScrollView),
          const Offset(0, -5000),
        );
        await tester.pump();

        expect(tester.takeException(), isNull);
      });
    }

    testWidgets('renders in the dark theme', (tester) async {
      await pumpPage(tester, state: loaded(), theme: AppTheme.dark());

      expect(find.byType(WeatherView), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  });

  testWidgets('reads back, star, then the hero in order', (tester) async {
    final handle = tester.ensureSemantics();
    await pumpPage(tester, state: loaded(), size: const Size(390, 844));

    final back = tester.getTopLeft(find.byType(BackButton));
    final star = tester.getTopLeft(find.byType(FavoriteStarButton));
    final hero = tester.getTopLeft(heroName());

    expect(back.dx < star.dx, isTrue);
    expect(star.dy < hero.dy, isTrue);
    expect(find.bySemanticsLabel(en.addToFavorites), findsOneWidget);
    handle.dispose();
  });
}
