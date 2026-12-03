import 'package:auto_route/auto_route.dart';
import 'package:injectable/injectable.dart';
import 'package:weather_app/app/router/app_router.gr.dart';
import 'package:weather_app/app/router/guards/onboarding_guard.dart';

/// The app's typed routes.
///
/// The main shell is the start route; [OnboardingGuard] sends a first-time
/// user to onboarding first (F1). Search sits at the root so both onboarding
/// and the shell can push it (F2, F6). The shell holds the `/home`,
/// `/favorites` and `/settings` tabs. Day detail (F5) is a root route that
/// receives its `DailyForecast` as a typed argument. City weather (F4) takes
/// a typed `City` and fills its `/city/:lat/:lon` path from it.
///
/// The dev log viewer (F8) is a root route at `/dev/logs`. It has no guard: it
/// is reachable only from Settings' dev-only section, and v1 has no deep
/// links.
@AutoRouterConfig()
@lazySingleton
class AppRouter extends RootStackRouter {
  /// Creates the router with its [_onboardingGuard].
  new(this._onboardingGuard);

  final OnboardingGuard _onboardingGuard;

  @override
  List<AutoRoute> get routes => [
    AutoRoute(page: OnboardingRoute.page, path: '/onboarding'),
    AutoRoute(
      page: MainShellRoute.page,
      path: '/',
      initial: true,
      guards: [_onboardingGuard],
      children: [
        AutoRoute(page: HomeRoute.page, path: 'home', initial: true),
        AutoRoute(page: FavoritesRoute.page, path: 'favorites'),
        AutoRoute(page: SettingsRoute.page, path: 'settings'),
      ],
    ),
    AutoRoute(page: SearchRoute.page, path: '/search'),
    AutoRoute(page: CityWeatherRoute.page, path: '/city/:lat/:lon'),
    AutoRoute(page: DayDetailRoute.page, path: '/city/day'),
    AutoRoute(page: LogsRoute.page, path: '/dev/logs'),
  ];
}
