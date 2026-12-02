import 'package:auto_route/auto_route.dart';
import 'package:injectable/injectable.dart';
import 'package:weather_app/app/router/app_router.gr.dart';
import 'package:weather_app/app/router/guards/onboarding_guard.dart';

/// The app's typed routes.
///
/// The main shell is the start route; [OnboardingGuard] sends a first-time
/// user to onboarding first (F1). Search sits at the root so both onboarding
/// and the shell can push it (F2, F6). Phase 4 adds the `/home`, `/favorites`
/// and `/settings` children under the shell.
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
    ),
    AutoRoute(page: SearchRoute.page, path: '/search'),
  ];
}
