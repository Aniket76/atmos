import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:weather_app/core/error/failures.dart';
import 'package:weather_app/core/l10n/l10n.dart';
import 'package:weather_app/core/widgets/error_action.dart';
import 'package:weather_app/features/onboarding/presentation/widgets/location_access_sheet.dart';

import '../../../../helpers/pump_app.dart';

void main() {
  final en = lookupAppLocalizations(const Locale('en'));

  group('LocationAccessSheet', () {
    late BuildContext context;

    // The sheet's result, set by [open]. Not returned from [open]: an async
    // function would wait for it, and nothing picks until the test taps.
    late Future<ErrorAction?> result;

    Future<void> open(
      WidgetTester tester, {
      Failure failure = const Failure.locationPermanentlyDenied(),
      Locale locale = const Locale('en'),
      double textScale = 1,
      bool disableAnimations = false,
      bool settle = true,
    }) async {
      await tester.pumpApp(
        Builder(
          builder: (c) {
            context = c;
            return const SizedBox.shrink();
          },
        ),
        locale: locale,
        textScale: textScale,
        disableAnimations: disableAnimations,
      );
      result = showLocationAccessSheet(context, failure: failure);
      if (settle) {
        await tester.pumpAndSettle();
      } else {
        await tester.pump();
      }
    }

    testWidgets(
      'shows the permanently-denied copy and pops with openAppSettings',
      (tester) async {
        await open(tester);

        expect(find.text(en.errorLocationPermanentlyDeniedTitle), findsOne);
        expect(find.text(en.errorLocationPermanentlyDeniedBody), findsOne);
        expect(find.byIcon(Icons.location_off_rounded), findsOne);

        await tester.tap(find.text(en.openSettings));
        await tester.pumpAndSettle();

        expect(await result, ErrorAction.openAppSettings);
        expect(find.byType(LocationAccessSheet), findsNothing);
      },
    );

    testWidgets('pops with search from the secondary button', (tester) async {
      await open(tester);

      await tester.tap(find.text(en.searchCity));
      await tester.pumpAndSettle();

      expect(await result, ErrorAction.search);
    });

    testWidgets(
      'shows the services-off copy and pops with enableLocationService',
      (tester) async {
        await open(tester, failure: const Failure.locationServiceDisabled());

        expect(find.text(en.errorLocationServiceDisabledTitle), findsOne);
        expect(find.text(en.errorLocationServiceDisabledBody), findsOne);

        await tester.tap(find.text(en.turnOnLocation));
        await tester.pumpAndSettle();

        expect(await result, ErrorAction.enableLocationService);
      },
    );

    testWidgets('pops with null when dismissed', (tester) async {
      await open(tester);

      await tester.tapAt(const Offset(10, 10));
      await tester.pumpAndSettle();

      expect(await result, isNull);
      expect(find.byType(LocationAccessSheet), findsNothing);
    });

    testWidgets('marks the title as a header', (tester) async {
      final handle = tester.ensureSemantics();
      await open(tester);

      expect(
        tester.getSemantics(find.text(en.errorLocationPermanentlyDeniedTitle)),
        isSemantics(isHeader: true),
      );
      handle.dispose();
    });

    for (final size in const [Size(390, 844), Size(320, 568)]) {
      testWidgets('does not overflow at text scale 2.0 on $size', (
        tester,
      ) async {
        tester.view
          ..physicalSize = size
          ..devicePixelRatio = 1;
        addTearDown(tester.view.reset);

        await open(tester, textScale: 2);

        expect(tester.takeException(), isNull);
        await tester.scrollUntilVisible(
          find.text(en.searchCity),
          100,
          scrollable: find.descendant(
            of: find.byType(LocationAccessSheet),
            matching: find.byType(Scrollable),
          ),
        );
        expect(tester.takeException(), isNull);
      });
    }

    testWidgets('opens fully on the first frame when animations are disabled', (
      tester,
    ) async {
      await open(tester, disableAnimations: true, settle: false);

      final firstFrame = tester.getTopLeft(find.byType(LocationAccessSheet));
      await tester.pumpAndSettle();

      expect(tester.getTopLeft(find.byType(LocationAccessSheet)), firstFrame);
    });

    testWidgets('shows the Hindi copy under hi', (tester) async {
      final hi = lookupAppLocalizations(const Locale('hi'));
      await open(tester, locale: const Locale('hi'));

      expect(find.text(hi.errorLocationPermanentlyDeniedTitle), findsOne);
      expect(find.text(hi.openSettings), findsOne);
      expect(find.text(hi.searchCity), findsOne);
    });

    testWidgets('asserts when the failure is not a blocked-location one', (
      tester,
    ) async {
      await tester.pumpApp(
        Builder(
          builder: (c) {
            context = c;
            return const SizedBox.shrink();
          },
        ),
      );

      const others = [
        Failure.network(),
        Failure.server(),
        Failure.unauthorized(),
        Failure.notFound(),
        Failure.rateLimit(),
        Failure.cache(),
        Failure.locationPermissionDenied(),
        Failure.unknown(),
      ];
      for (final failure in others) {
        expect(
          () => showLocationAccessSheet(context, failure: failure),
          throwsAssertionError,
          reason: '$failure',
        );
      }
    });
  });
}
