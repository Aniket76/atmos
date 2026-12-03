import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:weather_app/app/app.dart';
import 'package:weather_app/app/router/app_router.dart';
import 'package:weather_app/app/router/app_router.gr.dart';
import 'package:weather_app/app/router/guards/onboarding_guard.dart';
import 'package:weather_app/app/theme/app_theme.dart';
import 'package:weather_app/app/theme/tokens/app_durations.dart';
import 'package:weather_app/app/view/main_shell_page.dart';
import 'package:weather_app/core/config/app_config.dart';
import 'package:weather_app/core/config/flavor.dart';
import 'package:weather_app/core/di/injection.dart';
import 'package:weather_app/core/error/failures.dart';
import 'package:weather_app/core/error/result.dart';
import 'package:weather_app/core/l10n/l10n.dart';
import 'package:weather_app/core/monitoring/app_logger.dart';
import 'package:weather_app/core/widgets/flavor_banner.dart';
import 'package:weather_app/features/favorites/presentation/cubit/favorites_cubit.dart';
import 'package:weather_app/features/favorites/presentation/cubit/favorites_state.dart';
import 'package:weather_app/features/favorites/presentation/pages/favorites_page.dart';
import 'package:weather_app/features/onboarding/domain/usecases/get_onboarding_status_use_case.dart';
import 'package:weather_app/features/onboarding/presentation/cubit/onboarding_cubit.dart';
import 'package:weather_app/features/onboarding/presentation/cubit/onboarding_state.dart';
import 'package:weather_app/features/onboarding/presentation/pages/onboarding_page.dart';
import 'package:weather_app/features/settings/domain/entities/app_language.dart';
import 'package:weather_app/features/settings/domain/entities/app_settings.dart';
import 'package:weather_app/features/settings/domain/entities/app_theme_mode.dart';
import 'package:weather_app/features/settings/presentation/cubit/app_settings_cubit.dart';
import 'package:weather_app/features/settings/presentation/pages/settings_page.dart';
import 'package:weather_app/features/weather/presentation/bloc/weather_bloc.dart';
import 'package:weather_app/features/weather/presentation/bloc/weather_event.dart';
import 'package:weather_app/features/weather/presentation/bloc/weather_state.dart';
import 'package:weather_app/features/weather/presentation/bloc/weather_target.dart';
import 'package:weather_app/features/weather/presentation/pages/home_page.dart';

import '../helpers/fake_native_splash.dart';
import '../helpers/pump_app.dart';

class _MockGetOnboardingStatus extends Mock implements GetOnboardingStatus;

class _MockAppLogger extends Mock implements AppLogger;

class _MockOnboardingCubit extends MockCubit<OnboardingState>
    implements OnboardingCubit;

class _MockWeatherBloc extends MockBloc<WeatherEvent, WeatherState>
    implements WeatherBloc;

class _MockFavoritesCubit extends MockCubit<FavoritesState>
    implements FavoritesCubit;

/// Lets a test change the settings the way Phase 4's update methods will,
/// without adding a test-only API to the real cubit.
class _TestAppSettingsCubit extends AppSettingsCubit {
  new(super.initialState);

  void set(AppSettings settings) => emit(settings);
}

void main() {
  late _MockGetOnboardingStatus getOnboardingStatus;
  late FakeNativeSplash splash;
  late AppRouter router;
  late _TestAppSettingsCubit cubit;
  late _MockOnboardingCubit onboardingCubit;
  late _MockWeatherBloc weatherBloc;
  late StreamController<OnboardingState> onboardingStates;

  setUp(() {
    onboardingCubit = _MockOnboardingCubit();
    onboardingStates = StreamController<OnboardingState>.broadcast();
    whenListen(
      onboardingCubit,
      onboardingStates.stream,
      initialState: const OnboardingState.idle(),
    );
    getIt.registerFactory<OnboardingCubit>(() => onboardingCubit);
    // Static `noLocation`, so pumpAndSettle settles: the loading skeleton's
    // shimmer never would.
    weatherBloc = _MockWeatherBloc();
    whenListen(
      weatherBloc,
      const Stream<WeatherState>.empty(),
      initialState: const WeatherState.noLocation(),
    );
    getIt.registerFactoryParam<WeatherBloc, WeatherTarget, void>(
      (_, _) => weatherBloc,
    );
    // The Favourites tab: a static empty list, so pumpAndSettle settles.
    final favoritesCubit = _MockFavoritesCubit();
    whenListen(
      favoritesCubit,
      const Stream<FavoritesState>.empty(),
      initialState: FavoritesState.loaded(
        items: const [],
        now: DateTime.utc(2026),
      ),
    );
    when(favoritesCubit.start).thenReturn(null);
    getIt.registerFactory<FavoritesCubit>(() => favoritesCubit);
    getOnboardingStatus = _MockGetOnboardingStatus();
    splash = FakeNativeSplash();
    router = AppRouter(OnboardingGuard(getOnboardingStatus, _MockAppLogger()));
    getIt.registerFactoryParam<AppSettingsCubit, AppSettings, dynamic>(
      (settings, _) => cubit = _TestAppSettingsCubit(settings),
    );
  });

  // very_good test runs every file in one isolate, so getIt must be empty
  // again for the next file.
  tearDown(() async {
    await onboardingStates.close();
    router.dispose();
    await getIt.reset();
  });

  Future<void> pumpApp(
    WidgetTester tester, {
    AppSettings settings = AppSettings.defaults,
    Flavor flavor = Flavor.dev,
    AppConfig? config,
    FutureOr<Result<bool>> Function()? status,
  }) async {
    when(getOnboardingStatus.call).thenAnswer(
      (_) async =>
          status != null ? await status() : const Result<bool>.success(true),
    );
    await tester.pumpWidget(
      App(
        config: config ?? testConfig(flavor),
        initialSettings: settings,
        router: router,
        nativeSplash: splash,
      ),
    );
  }

  MaterialApp materialApp(WidgetTester tester) =>
      tester.widget<MaterialApp>(find.byType(MaterialApp));

  group('App', () {
    testWidgets('renders without the debug banner', (tester) async {
      await pumpApp(tester);

      expect(materialApp(tester).debugShowCheckedModeBanner, isFalse);
    });

    testWidgets('uses the Atmos light and dark themes and the base theme '
        'animation', (tester) async {
      await pumpApp(tester);

      final app = materialApp(tester);
      expect(app.theme?.colorScheme, AppTheme.lightScheme);
      expect(app.darkTheme?.colorScheme, AppTheme.darkScheme);
      expect(app.themeAnimationDuration, AppDurations.base);
      expect(app.themeAnimationCurve, AppDurations.baseCurve);
    });

    testWidgets('supports en and hi', (tester) async {
      await pumpApp(tester);

      final app = materialApp(tester);
      expect(
        app.localizationsDelegates,
        AppLocalizations.localizationsDelegates,
      );
      expect(app.supportedLocales, const [Locale('en'), Locale('hi')]);
    });

    testWidgets('exposes the config to widgets below MaterialApp', (
      tester,
    ) async {
      final config = testConfig();
      await pumpApp(tester, config: config);
      await tester.pumpAndSettle();

      final context = tester.element(find.byType(MainShellPage));
      expect(context.read<AppConfig>(), same(config));
    });

    testWidgets("draws the DEV ribbon above the router's navigator in dev", (
      tester,
    ) async {
      await pumpApp(tester);
      await tester.pumpAndSettle();

      final banner = tester.widget<FlavorBanner>(find.byType(FlavorBanner));
      expect(banner.flavor, Flavor.dev);
      expect(
        find.ancestor(
          of: find.byType(Navigator),
          matching: find.byType(Banner),
        ),
        findsOneWidget,
      );
    });

    testWidgets('draws the DEV ribbon on the first frame', (tester) async {
      await pumpApp(tester);

      expect(find.byType(Banner), findsOneWidget);
    });

    testWidgets('draws no ribbon in prod', (tester) async {
      await pumpApp(tester, flavor: Flavor.prod);
      await tester.pumpAndSettle();

      expect(find.byType(FlavorBanner), findsOneWidget);
      expect(find.byType(Banner), findsNothing);
    });
  });

  group('App settings', () {
    testWidgets('uses the saved dark theme on the first frame', (tester) async {
      tester.platformDispatcher.platformBrightnessTestValue = Brightness.light;
      addTearDown(tester.platformDispatcher.clearPlatformBrightnessTestValue);

      await pumpApp(
        tester,
        settings: AppSettings.defaults.copyWith(themeMode: AppThemeMode.dark),
      );

      expect(materialApp(tester).themeMode, ThemeMode.dark);
    });

    testWidgets('uses the saved light theme', (tester) async {
      await pumpApp(
        tester,
        settings: AppSettings.defaults.copyWith(themeMode: AppThemeMode.light),
      );

      expect(materialApp(tester).themeMode, ThemeMode.light);
    });

    testWidgets('follows the system theme when nothing is saved', (
      tester,
    ) async {
      await pumpApp(tester);

      expect(materialApp(tester).themeMode, ThemeMode.system);
    });

    testWidgets('uses the saved Hindi locale on the first frame', (
      tester,
    ) async {
      tester.platformDispatcher.localesTestValue = [const Locale('en')];
      addTearDown(tester.platformDispatcher.clearLocalesTestValue);

      await pumpApp(
        tester,
        settings: AppSettings.defaults.copyWith(language: AppLanguage.hi),
      );

      expect(materialApp(tester).locale, const Locale('hi'));
      await tester.pumpAndSettle();
      final context = tester.element(find.byType(MainShellPage));
      expect(Localizations.localeOf(context), const Locale('hi'));
    });

    testWidgets('uses the saved English locale', (tester) async {
      tester.platformDispatcher.localesTestValue = [const Locale('hi', 'IN')];
      addTearDown(tester.platformDispatcher.clearLocalesTestValue);

      await pumpApp(
        tester,
        settings: AppSettings.defaults.copyWith(language: AppLanguage.en),
      );

      expect(materialApp(tester).locale, const Locale('en'));
    });

    testWidgets('leaves the locale to the device when no language is saved', (
      tester,
    ) async {
      await pumpApp(tester);

      expect(materialApp(tester).locale, isNull);
    });

    testWidgets('follows a settings change from the cubit', (tester) async {
      await pumpApp(tester);
      await tester.pumpAndSettle();

      cubit.set(AppSettings.defaults.copyWith(themeMode: AppThemeMode.dark));
      await tester.pumpAndSettle();

      expect(materialApp(tester).themeMode, ThemeMode.dark);
    });

    for (final (device, expected, tabHome) in [
      (const Locale('hi', 'IN'), const Locale('hi'), 'होम'),
      (const Locale('en', 'IN'), const Locale('en'), 'Home'),
      (const Locale('fr', 'FR'), const Locale('en'), 'Home'),
    ]) {
      testWidgets('resolves $expected when the device language is $device '
          'and no language is saved', (tester) async {
        tester.platformDispatcher.localesTestValue = [device];
        addTearDown(tester.platformDispatcher.clearLocalesTestValue);

        await pumpApp(tester);
        await tester.pumpAndSettle();

        final context = tester.element(find.byType(MainShellPage));
        expect(Localizations.localeOf(context), expected);
        expect(context.l10n.tabHome, tabHome);
      });
    }
  });

  group('App start screen', () {
    testWidgets('opens onboarding first when onboarding is not completed', (
      tester,
    ) async {
      await pumpApp(tester, status: () => const Result<bool>.success(false));
      await tester.pumpAndSettle();

      expect(find.byType(OnboardingPage), findsOneWidget);
      expect(find.byType(MainShellPage), findsNothing);
    });

    testWidgets('opens the main shell on the Home tab', (tester) async {
      await pumpApp(tester);
      await tester.pumpAndSettle();

      expect(find.byType(HomePage), findsOneWidget);
    });

    testWidgets('switches to the Favourites and Settings tabs', (tester) async {
      await pumpApp(tester);
      await tester.pumpAndSettle();

      await tester.tap(find.text('Favourites'));
      await tester.pumpAndSettle();
      expect(find.byType(FavoritesPage), findsOneWidget);

      await tester.tap(find.text('Settings'));
      await tester.pumpAndSettle();
      expect(find.byType(SettingsPage), findsOneWidget);
    });

    testWidgets('opens the main shell first when onboarding is completed', (
      tester,
    ) async {
      await pumpApp(tester);
      await tester.pumpAndSettle();

      expect(find.byType(MainShellPage), findsOneWidget);
      expect(find.byType(OnboardingPage), findsNothing);
    });

    testWidgets('opens onboarding when the onboarding status cannot be read', (
      tester,
    ) async {
      await pumpApp(
        tester,
        status: () => const Result<bool>.err(Failure.cache()),
      );
      await tester.pumpAndSettle();

      expect(find.byType(OnboardingPage), findsOneWidget);
    });

    testWidgets('shows the main shell and removes onboarding when onboarding '
        'completes', (tester) async {
      await pumpApp(tester, status: () => const Result<bool>.success(false));
      await tester.pumpAndSettle();
      expect(find.byType(OnboardingPage), findsOneWidget);

      onboardingStates.add(const OnboardingState.completed());
      await tester.pumpAndSettle();

      expect(find.byType(MainShellPage), findsOneWidget);
      expect(find.byType(OnboardingPage), findsNothing);
      expect(
        router.stack.map((page) => page.name),
        isNot(contains(OnboardingRoute.name)),
      );
    });
  });

  group('App native splash', () {
    testWidgets('removes the native splash once, only after the start route '
        'is drawn', (tester) async {
      final status = Completer<Result<bool>>();
      await pumpApp(tester, status: () => status.future);
      await tester.pump();

      expect(splash.removeCalls, 0);

      status.complete(const Result<bool>.success(true));
      await tester.pumpAndSettle();

      expect(find.byType(MainShellPage), findsOneWidget);
      expect(splash.removeCalls, 1);
    });

    testWidgets('does not remove the splash again after later navigation', (
      tester,
    ) async {
      await pumpApp(tester);
      await tester.pumpAndSettle();

      unawaited(router.push(OnboardingRoute(onComplete: () {})));
      await tester.pumpAndSettle();

      expect(find.byType(OnboardingPage), findsOneWidget);
      expect(splash.removeCalls, 1);
    });

    testWidgets('does not remove the splash again when the theme changes', (
      tester,
    ) async {
      await pumpApp(tester);
      await tester.pumpAndSettle();

      cubit.set(AppSettings.defaults.copyWith(themeMode: AppThemeMode.dark));
      await tester.pumpAndSettle();

      expect(splash.removeCalls, 1);
    });

    testWidgets('never preserves the splash itself', (tester) async {
      await pumpApp(tester);
      await tester.pumpAndSettle();

      expect(splash.preserveCalls, 0);
    });
  });
}
