import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:weather_app/core/config/flavor.dart';
import 'package:weather_app/core/error/failures.dart';
import 'package:weather_app/core/widgets/app_error_view.dart';
import 'package:weather_app/core/widgets/empty_state_view.dart';
import 'package:weather_app/core/widgets/error_action.dart';
import 'package:weather_app/core/widgets/failure_context.dart';

import '../../helpers/pump_app.dart';

typedef _Expected = ({
  IconData icon,
  String title,
  String body,
  (String, ErrorAction) primary,
  (String, ErrorAction)? secondary,
});

void main() {
  group('AppErrorView', () {
    const retry = ('Retry', ErrorAction.retry);
    const searchCity = ('Search a city', ErrorAction.search);
    const generic = (
      icon: Icons.cloud_off_rounded,
      title: 'Something went wrong',
      body: "We couldn't load the weather. Please try again.",
      primary: retry,
      secondary: null,
    );

    // DESIGN.md §8.3, plus the two rows added for slice E (Q2-E1).
    final cases = <(Failure, _Expected)>[
      (
        const Failure.network(),
        (
          icon: Icons.cloud_off_rounded,
          title: "You're offline",
          body: 'Connect to the internet to load the forecast.',
          primary: retry,
          secondary: null,
        ),
      ),
      (
        const Failure.unauthorized(),
        (
          icon: Icons.cloud_off_rounded,
          title: 'Weather service unavailable',
          body:
              "We couldn't connect to the weather service. "
              'Please try again later.',
          primary: retry,
          secondary: null,
        ),
      ),
      (
        const Failure.notFound(),
        (
          icon: Icons.search_off_rounded,
          title: 'City not found',
          body: "We couldn't find weather for this place.",
          primary: ('Search again', ErrorAction.search),
          secondary: null,
        ),
      ),
      (
        const Failure.rateLimit(),
        (
          icon: Icons.cloud_off_rounded,
          title: 'Too many requests',
          body: 'Please wait a minute and try again.',
          primary: retry,
          secondary: null,
        ),
      ),
      (const Failure.server(statusCode: 503), generic),
      (const Failure.server(), generic),
      (const Failure.unknown(), generic),
      (const Failure.cache(), generic),
      (
        const Failure.locationPermissionDenied(),
        (
          icon: Icons.location_off_rounded,
          title: 'Location access needed',
          body:
              'Allow location to see weather where you are, '
              'or search for a city.',
          primary: ('Allow location', ErrorAction.requestLocationPermission),
          secondary: searchCity,
        ),
      ),
      (
        const Failure.locationPermanentlyDenied(),
        (
          icon: Icons.location_off_rounded,
          title: 'Location access is off',
          body: 'Allow location for Weather in Settings, or search for a city.',
          primary: ('Open settings', ErrorAction.openAppSettings),
          secondary: searchCity,
        ),
      ),
      (
        const Failure.locationServiceDisabled(),
        (
          icon: Icons.location_off_rounded,
          title: 'Location services are off',
          body: 'Turn on location to see weather where you are.',
          primary: ('Turn on location', ErrorAction.enableLocationService),
          secondary: searchCity,
        ),
      ),
    ];

    for (final (failure, expected) in cases) {
      testWidgets('maps $failure to its copy and actions', (tester) async {
        final actions = <ErrorAction>[];
        await tester.pumpApp(
          AppErrorView(failure: failure, onAction: actions.add),
          flavor: Flavor.prod,
        );

        final view = tester.widget<EmptyStateView>(find.byType(EmptyStateView));
        expect(view.icon, expected.icon);
        expect(view.title, expected.title);
        expect(view.body, expected.body);
        expect(view.hint, isNull);

        final (primaryLabel, primaryAction) = expected.primary;
        expect(view.primaryAction?.label, primaryLabel);
        await tester.tap(find.text(primaryLabel));
        expect(actions, [primaryAction]);

        final secondary = expected.secondary;
        if (secondary == null) {
          expect(view.secondaryAction, isNull);
        } else {
          final (secondaryLabel, secondaryAction) = secondary;
          expect(view.secondaryAction?.label, secondaryLabel);
          await tester.tap(find.text(secondaryLabel));
          expect(actions, [primaryAction, secondaryAction]);
        }
      });
    }

    testWidgets('shows the API key hint for a 401 in the dev flavor', (
      tester,
    ) async {
      await tester.pumpApp(
        AppErrorView(failure: const Failure.unauthorized(), onAction: (_) {}),
      );

      expect(
        find.text('401 — check OPENWEATHER_API_KEY in env/dev.json'),
        findsOneWidget,
      );
    });

    testWidgets('never shows the dev hint in the prod flavor', (tester) async {
      await tester.pumpApp(
        AppErrorView(failure: const Failure.unauthorized(), onAction: (_) {}),
        flavor: Flavor.prod,
      );

      expect(find.textContaining('OPENWEATHER_API_KEY'), findsNothing);
    });

    testWidgets('has no dev hint for failures without a setup cause', (
      tester,
    ) async {
      await tester.pumpApp(
        AppErrorView(failure: const Failure.network(), onAction: (_) {}),
      );

      final view = tester.widget<EmptyStateView>(find.byType(EmptyStateView));
      expect(view.hint, isNull);
    });

    testWidgets('shows the Hindi copy under hi', (tester) async {
      await tester.pumpApp(
        AppErrorView(failure: const Failure.network(), onAction: (_) {}),
        locale: const Locale('hi'),
      );

      expect(find.text('आप ऑफ़लाइन हैं'), findsOneWidget);
      expect(find.text('फिर कोशिश करें'), findsOneWidget);
    });
  });

  group('AppErrorView in the search context', () {
    testWidgets('shows the search copy when failureContext is search', (
      tester,
    ) async {
      final actions = <ErrorAction>[];
      await tester.pumpApp(
        AppErrorView(
          failure: const Failure.server(statusCode: 500),
          failureContext: FailureContext.search,
          onAction: actions.add,
        ),
      );

      expect(
        find.text("We couldn't search right now. Please try again."),
        findsOneWidget,
      );
      await tester.tap(find.text('Retry'));
      expect(actions, [ErrorAction.retry]);
    });

    testWidgets('shows the dev hint for a 401 in the search context', (
      tester,
    ) async {
      await tester.pumpApp(
        AppErrorView(
          failure: const Failure.unauthorized(),
          failureContext: FailureContext.search,
          onAction: (_) {},
        ),
      );

      expect(
        find.text('401 — check OPENWEATHER_API_KEY in env/dev.json'),
        findsOneWidget,
      );
    });
  });
}
