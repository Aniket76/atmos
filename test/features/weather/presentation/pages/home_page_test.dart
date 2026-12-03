import 'dart:async';

import 'package:auto_route/auto_route.dart';
import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:weather_app/app/router/app_router.gr.dart';
import 'package:weather_app/core/config/flavor.dart';
import 'package:weather_app/core/di/injection.dart';
import 'package:weather_app/core/error/failures.dart';
import 'package:weather_app/core/l10n/l10n.dart';
import 'package:weather_app/core/utils/units.dart';
import 'package:weather_app/core/widgets/app_button.dart';
import 'package:weather_app/core/widgets/app_icon_button.dart';
import 'package:weather_app/core/widgets/app_loader.dart';
import 'package:weather_app/core/widgets/location_access_sheet.dart';
import 'package:weather_app/features/location/domain/entities/city.dart';
import 'package:weather_app/features/search/domain/entities/search_purpose.dart';
import 'package:weather_app/features/settings/domain/entities/app_settings.dart';
import 'package:weather_app/features/settings/presentation/cubit/app_settings_cubit.dart';
import 'package:weather_app/features/weather/domain/entities/weather_bundle.dart';
import 'package:weather_app/features/weather/presentation/bloc/weather_bloc.dart';
import 'package:weather_app/features/weather/presentation/bloc/weather_event.dart';
import 'package:weather_app/features/weather/presentation/bloc/weather_state.dart';
import 'package:weather_app/features/weather/presentation/bloc/weather_target.dart';
import 'package:weather_app/features/weather/presentation/pages/home_page.dart';
import 'package:weather_app/features/weather/presentation/widgets/daily_forecast_row.dart';
import 'package:weather_app/features/weather/presentation/widgets/weather_view.dart';

import '../../../../helpers/pump_app.dart';
import '../../../../helpers/weather_fixtures.dart';

class _MockWeatherBloc extends MockBloc<WeatherEvent, WeatherState>
    implements WeatherBloc;

class _MockStackRouter extends Mock implements StackRouter;

/// Lets a test change the settings the way F8's update methods will.
class _TestAppSettingsCubit extends AppSettingsCubit {
  new(super.initialState);

  void set(AppSettings settings) => emit(settings);
}

void main() {
  final en = lookupAppLocalizations(const Locale('en'));
  final now = DateTime.utc(2026, 12, 3, 12);
  final bundle = WeatherBundle.placeholder().copyWith(
    city: pune,
    fetchedAt: now,
  );

  late _MockWeatherBloc bloc;
  late List<WeatherTarget> targets;
  late _MockStackRouter router;
  late StreamController<WeatherState> states;
  late _TestAppSettingsCubit settings;

  setUpAll(() {
    registerFallbackValue(SearchRoute());
    registerFallbackValue(const WeatherEvent.requested());
    registerFallbackValue(pune);
  });

  void start(WeatherState initial) {
    whenListen(bloc, states.stream, initialState: initial);
  }

  setUp(() {
    bloc = _MockWeatherBloc();
    router = _MockStackRouter();
    states = StreamController<WeatherState>.broadcast();
    settings = _TestAppSettingsCubit(AppSettings.defaults);
    when(() => router.push<City>(any())).thenAnswer((_) async => null);
    targets = [];
    getIt.registerFactoryParam<WeatherBloc, WeatherTarget, void>((target, _) {
      targets.add(target);
      return bloc;
    });
  });

  // very_good test runs every file in one isolate, so getIt must be empty
  // again for the next file.
  tearDown(() async {
    await states.close();
    await settings.close();
    await getIt.reset();
  });

  WeatherState loaded({
    bool refreshing = false,
    Failure? failure,
    bool stale = false,
  }) => WeatherState.loaded(
    bundle: stale ? bundle.copyWith(isStale: true) : bundle,
    now: now,
    isRefreshing: refreshing,
    refreshFailure: failure,
  );

  Future<void> pumpPage(
    WidgetTester tester, {
    required WeatherState state,
    Locale locale = const Locale('en'),
    Flavor flavor = Flavor.dev,
    Size size = const Size(390, 2400),
  }) async {
    start(state);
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
          child: const HomePage(),
        ),
      ),
      locale: locale,
      flavor: flavor,
    );
    await tester.pump();
  }

  Future<void> emit(WidgetTester tester, WeatherState state) async {
    states.add(state);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));
  }

  group('HomePage', () {
    testWidgets('adds requested when it opens', (tester) async {
      await pumpPage(tester, state: loaded());

      verify(() => bloc.add(const WeatherEvent.requested())).called(1);
    });

    testWidgets('creates the WeatherBloc for the current location', (
      tester,
    ) async {
      await pumpPage(tester, state: loaded());

      expect(targets, [const WeatherTarget.currentLocation()]);
    });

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
        final view = tester.widget<WeatherView>(find.byType(WeatherView));
        expect(view.onRefresh, isNull);
      });
    }

    testWidgets('shows the weather when loaded', (tester) async {
      await pumpPage(tester, state: loaded());

      expect(find.byType(WeatherView), findsOneWidget);
      expect(find.text('Pune'), findsOneWidget);
      expect(find.byType(AppLoader), findsNothing);
    });

    testWidgets('shows the stale pill and warning footer for stale data', (
      tester,
    ) async {
      await pumpPage(tester, state: loaded(stale: true));

      expect(find.byIcon(Icons.schedule_rounded), findsWidgets);
    });
  });

  group('no location', () {
    testWidgets('shows "Where should we look?" with both actions', (
      tester,
    ) async {
      await pumpPage(tester, state: const WeatherState.noLocation());

      expect(find.text(en.homeNoLocationTitle), findsOneWidget);
      expect(find.text(en.homeNoLocationBody), findsOneWidget);
      expect(find.text(en.enableLocation), findsOneWidget);
      expect(find.text(en.searchCity), findsOneWidget);
    });

    testWidgets('shows the primary loading while requesting', (tester) async {
      await pumpPage(
        tester,
        state: const WeatherState.noLocation(isRequesting: true),
      );

      final button = tester.widget<AppButton>(
        find.widgetWithText(AppButton, en.enableLocation),
      );
      expect(button.isLoading, isTrue);
    });

    testWidgets('adds locationAccessRequested from Enable location', (
      tester,
    ) async {
      await pumpPage(tester, state: const WeatherState.noLocation());

      await tester.tap(find.text(en.enableLocation));

      verify(() => bloc.add(const WeatherEvent.locationAccessRequested()))
          .called(1);
    });

    testWidgets('pushes Search in pick mode from Search a city and loads the '
        'returned city', (tester) async {
      when(() => router.push<City>(any())).thenAnswer((_) async => pune);
      await pumpPage(tester, state: const WeatherState.noLocation());

      await tester.tap(find.text(en.searchCity));
      await tester.pump();

      final route =
          verify(() => router.push<City>(captureAny())).captured.single
              as SearchRoute;
      expect(route.args!.purpose, SearchPurpose.pickHomeCity);
      verify(() => bloc.add(const WeatherEvent.homeCityPicked(pune))).called(1);
    });

    testWidgets('does nothing when Search returns no city', (tester) async {
      await pumpPage(tester, state: const WeatherState.noLocation());

      await tester.tap(find.text(en.searchCity));
      await tester.pump();

      verifyNever(() => bloc.add(any(that: isA<WeatherHomeCityPicked>())));
    });
  });

  group('blocked location sheet', () {
    for (final (label, failure, copy) in [
      (
        'permanently denied',
        const Failure.locationPermanentlyDenied(),
        'Open settings',
      ),
      (
        'services off',
        const Failure.locationServiceDisabled(),
        'Turn on location',
      ),
    ]) {
      testWidgets('opens the sheet when location is $label', (tester) async {
        await pumpPage(tester, state: const WeatherState.noLocation());

        await emit(tester, WeatherState.noLocation(blockedBy: failure));
        await tester.pumpAndSettle();

        expect(find.byType(LocationAccessSheet), findsOneWidget);
        expect(find.text(copy), findsOneWidget);
      });
    }

    Future<void> openSheet(WidgetTester tester) async {
      await pumpPage(tester, state: const WeatherState.noLocation());
      await emit(
        tester,
        const WeatherState.noLocation(
          blockedBy: Failure.locationPermanentlyDenied(),
        ),
      );
      await tester.pumpAndSettle();
    }

    testWidgets('opens app settings from the sheet', (tester) async {
      await openSheet(tester);

      await tester.tap(find.text('Open settings'));
      await tester.pumpAndSettle();

      verify(() => bloc.add(const WeatherEvent.appSettingsRequested()))
          .called(1);
    });

    testWidgets('opens location settings from the sheet', (tester) async {
      await pumpPage(tester, state: const WeatherState.noLocation());
      await emit(
        tester,
        const WeatherState.noLocation(
          blockedBy: Failure.locationServiceDisabled(),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('Turn on location'));
      await tester.pumpAndSettle();

      verify(() => bloc.add(const WeatherEvent.locationSettingsRequested()))
          .called(1);
    });

    testWidgets('picks a home city from the sheet', (tester) async {
      when(() => router.push<City>(any())).thenAnswer((_) async => pune);
      await openSheet(tester);

      // The empty state behind the sheet has the same button.
      await tester.tap(find.text(en.searchCity).last);
      await tester.pumpAndSettle();

      verify(() => bloc.add(const WeatherEvent.homeCityPicked(pune))).called(1);
    });

    testWidgets('does nothing when the sheet is dismissed', (tester) async {
      await openSheet(tester);

      await tester.tapAt(const Offset(10, 10));
      await tester.pumpAndSettle();

      verifyNever(() => bloc.add(const WeatherEvent.appSettingsRequested()));
      verifyNever(
        () => bloc.add(const WeatherEvent.locationSettingsRequested()),
      );
    });

    testWidgets('opens the sheet again on a second block', (tester) async {
      await openSheet(tester);
      await tester.tapAt(const Offset(10, 10));
      await tester.pumpAndSettle();

      await emit(tester, const WeatherState.noLocation(isRequesting: true));
      await emit(
        tester,
        const WeatherState.noLocation(
          blockedBy: Failure.locationPermanentlyDenied(),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byType(LocationAccessSheet), findsOneWidget);
    });
  });

  group('errors', () {
    const cases = <(String, Failure, String)>[
      ('Network', Failure.network(), "You're offline"),
      ('RateLimit', Failure.rateLimit(), 'Too many requests'),
      ('NotFound', Failure.notFound(), 'City not found'),
    ];
    for (final (label, failure, title) in cases) {
      testWidgets('shows AppErrorView for $label', (tester) async {
        await pumpPage(tester, state: WeatherState.error(failure));

        expect(find.text(title), findsOneWidget);
      });
    }

    testWidgets('shows the dev hint for Unauthorized in dev', (tester) async {
      await pumpPage(
        tester,
        state: const WeatherState.error(Failure.unauthorized()),
      );

      expect(find.text(en.errorUnauthorizedTitle), findsOneWidget);
    });

    testWidgets('shows a server error', (tester) async {
      await pumpPage(
        tester,
        state: const WeatherState.error(Failure.server(statusCode: 500)),
      );

      expect(find.byType(WeatherView), findsNothing);
    });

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
      when(() => router.push(any())).thenAnswer((_) async => null);
      await pumpPage(
        tester,
        state: const WeatherState.error(Failure.notFound()),
      );

      await tester.tap(find.text(en.searchAgain));

      final route =
          verify(() => router.push(captureAny())).captured.single
              as SearchRoute;
      expect(route.args?.purpose ?? SearchPurpose.browse, SearchPurpose.browse);
    });
  });

  group('location errors', () {
    for (final (label, failure, button, event) in [
      (
        'permission denied',
        const Failure.locationPermissionDenied(),
        'Allow location',
        const WeatherEvent.locationAccessRequested(),
      ),
      (
        'permanently denied',
        const Failure.locationPermanentlyDenied(),
        'Open settings',
        const WeatherEvent.appSettingsRequested(),
      ),
      (
        'services off',
        const Failure.locationServiceDisabled(),
        'Turn on location',
        const WeatherEvent.locationSettingsRequested(),
      ),
    ]) {
      testWidgets('adds the matching event for $label', (tester) async {
        await pumpPage(tester, state: WeatherState.error(failure));

        await tester.tap(find.text(button));

        verify(() => bloc.add(event)).called(1);
      });
    }
  });

  group('state changes', () {
    testWidgets('moves through every state without a sheet or snackbar', (
      tester,
    ) async {
      await pumpPage(tester, state: const WeatherState.initial());

      await emit(tester, const WeatherState.loading());
      await emit(tester, const WeatherState.error(Failure.network()));
      await emit(tester, loaded());
      await emit(tester, const WeatherState.noLocation());

      expect(find.byType(LocationAccessSheet), findsNothing);
      expect(find.byType(SnackBar), findsNothing);
    });

    testWidgets('ignores taps on the loading skeleton', (tester) async {
      await pumpPage(tester, state: const WeatherState.loading());

      final view = tester.widget<WeatherView>(find.byType(WeatherView));
      view.onDayTap(bundle.daily.first);

      verifyNever(() => router.push(any()));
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

    for (final failure in const <Failure>[
      Failure.server(),
      Failure.unauthorized(),
      Failure.notFound(),
      Failure.rateLimit(),
      Failure.cache(),
      Failure.locationPermissionDenied(),
      Failure.locationPermanentlyDenied(),
      Failure.locationServiceDisabled(),
      Failure.unknown(),
    ]) {
      testWidgets('shows a snackbar for a $failure refresh failure', (
        tester,
      ) async {
        await pumpPage(tester, state: loaded());

        await emit(tester, loaded(failure: failure));

        expect(find.byType(SnackBar), findsOneWidget);
        expect(find.text(en.noConnectionShowingSaved), findsNothing);
      });
    }

    testWidgets('adds refreshed on pull and completes when the refresh '
        'settles', (tester) async {
      // A phone-sized view, so the content scrolls like it does for real.
      await pumpPage(tester, state: loaded(), size: const Size(390, 844));

      expect(find.byType(RefreshIndicator), findsOneWidget);
      await tester.fling(find.text('Pune'), const Offset(0, 400), 1000);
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

  group('refresh that ends in another state', () {
    for (final (label, state) in [
      ('an error', const WeatherState.error(Failure.network())),
      ('no location', const WeatherState.noLocation()),
      ('loading', const WeatherState.loading()),
      ('initial', const WeatherState.initial()),
    ]) {
      testWidgets('ends the pull indicator when the state becomes $label', (
        tester,
      ) async {
        await pumpPage(tester, state: loaded(), size: const Size(390, 844));

        await tester.fling(find.text('Pune'), const Offset(0, 400), 1000);
        await tester.pump();
        await tester.pump(const Duration(seconds: 1));
        states.add(state);
        await tester.pump();

        // The skeleton's shimmer never settles, so pump a fixed time.
        await tester.pump(const Duration(seconds: 2));
        expect(find.byType(RefreshProgressIndicator), findsNothing);
      });
    }
  });

  group('navigation', () {
    testWidgets('pushes SearchRoute from the search button', (tester) async {
      when(() => router.push(any())).thenAnswer((_) async => null);
      await pumpPage(tester, state: loaded());

      final button = find.widgetWithIcon(AppIconButton, Icons.search_rounded);
      expect(tester.getSize(button), const Size.square(48));
      await tester.tap(button);

      verify(() => router.push(any(that: isA<SearchRoute>()))).called(1);
      expect(find.byTooltip('Search for a city'), findsOneWidget);
    });

    testWidgets('pushes DayDetailRoute with the tapped day, city and offset', (
      tester,
    ) async {
      when(() => router.push(any())).thenAnswer((_) async => null);
      await pumpPage(tester, state: loaded());

      await tester.tap(find.byType(DailyForecastRow).at(1));

      final route =
          verify(() => router.push(captureAny())).captured.single
              as DayDetailRoute;
      expect(route.args!.day, bundle.daily[1]);
      expect(route.args!.city, pune);
      expect(route.args!.utcOffset, bundle.current.timezoneOffset);
    });
  });

  group('units and language', () {
    testWidgets('rebuilds for a units change without adding an event', (
      tester,
    ) async {
      await pumpPage(tester, state: loaded());
      expect(find.text('°C', findRichText: true), findsOneWidget);

      settings.set(AppSettings.defaults.copyWith(units: Units.imperial));
      await tester.pump();
      await tester.pump();

      expect(find.text('°F', findRichText: true), findsOneWidget);
      verify(() => bloc.add(any())).called(1);
    });

    testWidgets('rebuilds for a locale change without adding an event', (
      tester,
    ) async {
      await pumpPage(tester, state: loaded());
      await pumpPage(tester, state: loaded(), locale: const Locale('hi'));

      expect(find.textContaining('अधिकतम'), findsWidgets);
      verifyNever(() => bloc.add(const WeatherEvent.refreshed()));
    });
  });
}
