import 'package:auto_route/auto_route.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:weather_app/app/router/app_router.dart';
import 'package:weather_app/app/router/app_router.gr.dart';
import 'package:weather_app/app/router/guards/onboarding_guard.dart';

class _MockOnboardingGuard extends Mock implements OnboardingGuard;

void main() {
  late _MockOnboardingGuard guard;
  late AppRouter router;

  AutoRoute routeNamed(String name) =>
      router.routes.singleWhere((route) => route.name == name);

  setUp(() {
    guard = _MockOnboardingGuard();
    router = AppRouter(guard);
  });

  tearDown(() => router.dispose());

  group('AppRouter', () {
    test('has the onboarding route at /onboarding', () {
      final route = routeNamed(OnboardingRoute.name);

      expect(route.path, '/onboarding');
      expect(route.guards, isEmpty);
    });

    test('has the main shell as the initial route at /, guarded by '
        'OnboardingGuard', () {
      final route = routeNamed(MainShellRoute.name);

      expect(route.path, '/');
      expect(route.initial, isTrue);
      expect(route.guards, [same(guard)]);
    });

    test('has search at /search with no guard', () {
      final route = routeNamed(SearchRoute.name);

      expect(route.path, '/search');
      expect(route.guards, isEmpty);
    });

    test('has Home (initial), Favourites and Settings under the shell', () {
      final children = routeNamed(MainShellRoute.name).children!;

      expect(children.map((r) => r.name), [
        HomeRoute.name,
        FavoritesRoute.name,
        SettingsRoute.name,
      ]);
      expect(children.map((r) => r.path), ['home', 'favorites', 'settings']);
      expect(children.first.initial, isTrue);
    });

    test('has day detail at /city/day with no guard', () {
      final route = routeNamed(DayDetailRoute.name);

      expect(route.path, '/city/day');
      expect(route.guards, isEmpty);
    });

    test('has exactly the onboarding, main shell, search and day detail '
        'root routes', () {
      expect(
        router.routes.map((route) => route.name),
        unorderedEquals([
          OnboardingRoute.name,
          MainShellRoute.name,
          SearchRoute.name,
          DayDetailRoute.name,
        ]),
      );
    });
  });
}
