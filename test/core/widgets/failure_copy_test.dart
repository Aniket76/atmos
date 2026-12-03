import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:weather_app/core/error/failures.dart';
import 'package:weather_app/core/l10n/l10n.dart';
import 'package:weather_app/core/widgets/error_action.dart';
import 'package:weather_app/core/widgets/failure_context.dart';
import 'package:weather_app/core/widgets/failure_copy.dart';

typedef _Expected = ({
  IconData icon,
  String title,
  String body,
  FailureCopyAction primary,
  FailureCopyAction? secondary,
});

void main() {
  final en = lookupAppLocalizations(const Locale('en'));

  group('FailureCopy', () {
    const retry = (label: 'Retry', action: ErrorAction.retry);
    const searchCity = (label: 'Search a city', action: ErrorAction.search);
    const generic = (
      icon: Icons.cloud_off_rounded,
      title: 'Something went wrong',
      body: "We couldn't load the weather. Please try again.",
      primary: retry,
      secondary: null,
    );

    // DESIGN.md §8.3: every Failure case.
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
          primary: (label: 'Search again', action: ErrorAction.search),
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
          primary: (
            label: 'Allow location',
            action: ErrorAction.requestLocationPermission,
          ),
          secondary: searchCity,
        ),
      ),
      (
        const Failure.locationPermanentlyDenied(),
        (
          icon: Icons.location_off_rounded,
          title: 'Location access is off',
          body: 'Allow location for Weather in Settings, or search for a city.',
          primary: (
            label: 'Open settings',
            action: ErrorAction.openAppSettings,
          ),
          secondary: searchCity,
        ),
      ),
      (
        const Failure.locationServiceDisabled(),
        (
          icon: Icons.location_off_rounded,
          title: 'Location services are off',
          body: 'Turn on location to see weather where you are.',
          primary: (
            label: 'Turn on location',
            action: ErrorAction.enableLocationService,
          ),
          secondary: searchCity,
        ),
      ),
    ];

    for (final (failure, expected) in cases) {
      test('maps $failure to its copy and actions', () {
        final copy = FailureCopy.of(failure, en);

        expect(copy.icon, expected.icon);
        expect(copy.title, expected.title);
        expect(copy.body, expected.body);
        expect(copy.primary, expected.primary);
        expect(copy.secondary, expected.secondary);
      });
    }

    test('only UnauthorizedFailure has a dev hint', () {
      for (final (failure, _) in cases) {
        final hint = FailureCopy.of(failure, en).devHint;
        switch (failure) {
          case UnauthorizedFailure():
            expect(hint, en.errorUnauthorizedDevHint);
          case NetworkFailure() ||
              ServerFailure() ||
              NotFoundFailure() ||
              RateLimitFailure() ||
              CacheFailure() ||
              LocationPermissionDeniedFailure() ||
              LocationPermanentlyDeniedFailure() ||
              LocationServiceDisabledFailure() ||
              UnknownFailure():
            expect(hint, isNull, reason: '$failure');
        }
      }
    });

    test('uses Hindi strings under hi', () {
      final hi = lookupAppLocalizations(const Locale('hi'));

      final copy = FailureCopy.of(const Failure.locationServiceDisabled(), hi);

      expect(copy.title, hi.errorLocationServiceDisabledTitle);
      expect(copy.body, hi.errorLocationServiceDisabledBody);
      expect(copy.primary.label, hi.turnOnLocation);
      expect(copy.secondary?.label, hi.searchCity);
      expect(copy.title, isNot(en.errorLocationServiceDisabledTitle));
    });
  });

  group('FailureCopy in the search context', () {
    FailureCopy search(Failure failure) =>
        FailureCopy.of(failure, en, context: FailureContext.search);

    for (final failure in <Failure>[
      const Failure.server(statusCode: 500),
      const Failure.unknown(),
      const Failure.cache(),
    ]) {
      test('uses the search body for $failure', () {
        final copy = search(failure);

        expect(copy.title, 'Something went wrong');
        expect(copy.body, "We couldn't search right now. Please try again.");
        expect(copy.primary, (label: 'Retry', action: ErrorAction.retry));
      });
    }

    test('uses the search offline copy for network', () {
      final copy = search(const Failure.network());

      expect(copy.title, "Can't search while offline");
      expect(
        copy.body,
        'Your recent cities still open with their saved weather.',
      );
      expect(copy.primary.action, ErrorAction.retry);
    });

    for (final failure in <Failure>[
      const Failure.unauthorized(),
      const Failure.rateLimit(),
      const Failure.notFound(),
    ]) {
      test('keeps the weather copy for $failure', () {
        final weather = FailureCopy.of(failure, en);
        final copy = search(failure);

        expect(copy.title, weather.title);
        expect(copy.body, weather.body);
        expect(copy.primary, weather.primary);
        expect(copy.devHint, weather.devHint);
      });
    }

    test('defaults to the weather context', () {
      expect(
        FailureCopy.of(const Failure.unknown(), en).body,
        "We couldn't load the weather. Please try again.",
      );
    });
  });
}
