import 'package:auto_route/auto_route.dart';
import 'package:injectable/injectable.dart';
import 'package:weather_app/app/router/app_router.gr.dart';
import 'package:weather_app/core/error/result.dart';
import 'package:weather_app/core/monitoring/app_logger.dart';
import 'package:weather_app/features/onboarding/domain/usecases/get_onboarding_status_use_case.dart';

/// Sends a first-time user to onboarding before the main shell.
///
/// Uses `redirectUntil`, so the navigation to the shell stays pending and
/// carries on once F2 marks onboarding complete.
@lazySingleton
class OnboardingGuard extends AutoRouteGuard {
  /// Creates the guard, which asks [_getOnboardingStatus].
  new(this._getOnboardingStatus, this._logger);

  final GetOnboardingStatus _getOnboardingStatus;
  final AppLogger _logger;

  @override
  Future<void> onNavigation(
    NavigationResolver resolver,
    StackRouter router,
  ) async {
    switch (await _getOnboardingStatus()) {
      case Success(value: true):
        resolver.next();
      case Success(value: false):
        resolver.redirectUntil(const OnboardingRoute());
      case Err(:final failure):
        // Onboarding is harmless to repeat; skipping it could leave the user
        // with no location source.
        _logger.warning(
          'Onboarding status unavailable ($failure); showing onboarding',
        );
        resolver.redirectUntil(const OnboardingRoute());
    }
  }
}
