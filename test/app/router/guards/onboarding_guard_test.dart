import 'package:auto_route/auto_route.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:weather_app/app/router/app_router.gr.dart';
import 'package:weather_app/app/router/guards/onboarding_guard.dart';
import 'package:weather_app/core/error/failures.dart';
import 'package:weather_app/core/error/result.dart';
import 'package:weather_app/core/monitoring/app_logger.dart';
import 'package:weather_app/features/onboarding/domain/usecases/get_onboarding_status_use_case.dart';

class _MockNavigationResolver extends Mock implements NavigationResolver;

class _MockStackRouter extends Mock implements StackRouter;

class _MockGetOnboardingStatus extends Mock implements GetOnboardingStatus;

class _MockAppLogger extends Mock implements AppLogger;

void main() {
  late _MockNavigationResolver resolver;
  late _MockStackRouter router;
  late _MockGetOnboardingStatus getOnboardingStatus;
  late _MockAppLogger logger;
  late OnboardingGuard guard;

  setUpAll(() => registerFallbackValue(OnboardingRoute(onComplete: () {})));

  setUp(() {
    resolver = _MockNavigationResolver();
    router = _MockStackRouter();
    getOnboardingStatus = _MockGetOnboardingStatus();
    logger = _MockAppLogger();
    guard = OnboardingGuard(getOnboardingStatus, logger);
  });

  void givenStatus(Result<bool> status) =>
      when(getOnboardingStatus.call).thenAnswer((_) async => status);

  group('OnboardingGuard', () {
    test('continues to the main shell when onboarding is completed', () async {
      givenStatus(const Result<bool>.success(true));

      await guard.onNavigation(resolver, router);

      verify(() => resolver.next()).called(1);
      verifyNever(() => resolver.redirectUntil(any()));
    });

    OnboardingRoute redirectedRoute() =>
        verify(() => resolver.redirectUntil(captureAny())).captured.single
            as OnboardingRoute;

    test('redirects until onboarding, which resumes the navigation when it '
        'completes', () async {
      givenStatus(const Result<bool>.success(false));

      await guard.onNavigation(resolver, router);

      final route = redirectedRoute();
      verifyNever(() => resolver.next(any()));
      verifyNever(() => logger.warning(any()));

      route.args!.onComplete();

      verify(() => resolver.next()).called(1);
    });

    test('redirects to onboarding and logs when the status cannot be read, and '
        'resumes when it completes', () async {
      givenStatus(const Result<bool>.err(Failure.cache()));

      await guard.onNavigation(resolver, router);

      final route = redirectedRoute();
      verifyNever(() => resolver.next(any()));
      verify(() => logger.warning(any(that: contains('showing onboarding'))))
          .called(1);

      route.args!.onComplete();

      verify(() => resolver.next()).called(1);
    });
  });
}
