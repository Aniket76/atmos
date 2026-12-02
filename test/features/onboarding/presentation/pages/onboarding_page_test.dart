import 'dart:async';

import 'package:auto_route/auto_route.dart';
import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:weather_app/app/router/app_router.gr.dart';
import 'package:weather_app/app/theme/app_theme.dart';
import 'package:weather_app/app/theme/extensions/condition_colors.dart';
import 'package:weather_app/app/theme/tokens/app_breakpoints.dart';
import 'package:weather_app/core/di/injection.dart';
import 'package:weather_app/core/error/failures.dart';
import 'package:weather_app/core/l10n/l10n.dart';
import 'package:weather_app/core/widgets/app_button.dart';
import 'package:weather_app/features/location/domain/entities/city.dart';
import 'package:weather_app/features/onboarding/presentation/cubit/onboarding_cubit.dart';
import 'package:weather_app/features/onboarding/presentation/cubit/onboarding_state.dart';
import 'package:weather_app/features/onboarding/presentation/pages/onboarding_page.dart';
import 'package:weather_app/features/onboarding/presentation/widgets/location_access_sheet.dart';
import 'package:weather_app/features/search/domain/entities/search_purpose.dart';

import '../../../../helpers/pump_app.dart';

class _MockOnboardingCubit extends MockCubit<OnboardingState>
    implements OnboardingCubit;

class _MockStackRouter extends Mock implements StackRouter;

void main() {
  const pune = City(
    name: 'Pune',
    state: 'Maharashtra',
    country: 'IN',
    lat: 18.52,
    lon: 73.86,
  );
  final en = lookupAppLocalizations(const Locale('en'));

  late _MockOnboardingCubit cubit;
  late _MockStackRouter router;
  late StreamController<OnboardingState> states;
  late int completeCalls;

  setUpAll(() {
    registerFallbackValue(SearchRoute());
    registerFallbackValue(pune);
  });

  setUp(() {
    cubit = _MockOnboardingCubit();
    router = _MockStackRouter();
    states = StreamController<OnboardingState>.broadcast();
    completeCalls = 0;

    whenListen(
      cubit,
      states.stream,
      initialState: const OnboardingState.idle(),
    );
    when(cubit.useMyLocation).thenAnswer((_) async {});
    when(() => cubit.homeCityPicked(any())).thenAnswer((_) async {});
    when(cubit.openAppSettings).thenAnswer((_) async {});
    when(cubit.openLocationSettings).thenAnswer((_) async {});
    when(() => router.push<City>(any())).thenAnswer((_) async => null);

    getIt.registerFactory<OnboardingCubit>(() => cubit);
  });

  // very_good test runs every file in one isolate, so getIt must be empty
  // again for the next file.
  tearDown(() async {
    await states.close();
    await getIt.reset();
  });

  Future<void> pumpPage(
    WidgetTester tester, {
    Size? size,
    ThemeData? theme,
    Locale locale = const Locale('en'),
    double textScale = 1,
    bool disableAnimations = false,
  }) async {
    if (size != null) {
      tester.view
        ..physicalSize = size
        ..devicePixelRatio = 1;
      addTearDown(tester.view.reset);
    }
    await tester.pumpApp(
      StackRouterScope(
        controller: router,
        stateHash: 0,
        child: OnboardingPage(onComplete: () => completeCalls++),
      ),
      theme: theme,
      locale: locale,
      textScale: textScale,
      disableAnimations: disableAnimations,
    );
  }

  Future<void> emit(WidgetTester tester, OnboardingState state) async {
    states.add(state);
    await tester.pumpAndSettle();
  }

  Finder pageScrollable() => find.descendant(
    of: find.byType(OnboardingPage),
    matching: find.byType(Scrollable),
  );

  AppButton button(WidgetTester tester, String label) =>
      tester.widget<AppButton>(find.widgetWithText(AppButton, label));

  SearchRoute pushedRoute() =>
      verify(() => router.push<City>(captureAny())).captured.single
          as SearchRoute;

  group('OnboardingPage', () {
    group('content', () {
      testWidgets('shows the title, body, both buttons and the privacy note', (
        tester,
      ) async {
        await pumpPage(tester);

        expect(find.text(en.onboardingTitle), findsOneWidget);
        expect(find.text(en.onboardingBody), findsOneWidget);
        expect(find.text(en.onboardingUseLocation), findsOneWidget);
        expect(find.text(en.onboardingSearchInstead), findsOneWidget);
        expect(find.text(en.onboardingPrivacyNote), findsOneWidget);
        expect(
          button(tester, en.onboardingUseLocation).icon,
          Icons.my_location_rounded,
        );
      });

      testWidgets('shows every string in Hindi under hi', (tester) async {
        final hi = lookupAppLocalizations(const Locale('hi'));
        await pumpPage(tester, locale: const Locale('hi'));

        expect(find.text(hi.onboardingTitle), findsOneWidget);
        expect(find.text(hi.onboardingBody), findsOneWidget);
        expect(find.text(hi.onboardingUseLocation), findsOneWidget);
        expect(find.text(hi.onboardingSearchInstead), findsOneWidget);
        expect(find.text(hi.onboardingPrivacyNote), findsOneWidget);
      });

      testWidgets('marks the title as a header and leaves the illustration '
          'out of semantics', (tester) async {
        final handle = tester.ensureSemantics();
        await pumpPage(tester);

        expect(
          tester.getSemantics(find.text(en.onboardingTitle)),
          isSemantics(isHeader: true),
        );
        expect(
          tester.widget<SvgPicture>(find.byType(SvgPicture)),
          isA<SvgPicture>().having(
            (svg) => svg.excludeFromSemantics,
            'excludeFromSemantics',
            isTrue,
          ),
        );
        handle.dispose();
      });

      testWidgets('uses the light clear-day container in the light theme', (
        tester,
      ) async {
        await pumpPage(tester);

        expect(_tintedPanel(ConditionColors.light), findsOneWidget);
      });

      testWidgets('uses the dark clear-day container in the dark theme', (
        tester,
      ) async {
        await pumpPage(tester, theme: AppTheme.dark());

        expect(_tintedPanel(ConditionColors.dark), findsOneWidget);
      });
    });

    group('use my location', () {
      testWidgets('asks the cubit to use the location when the primary button '
          'is tapped', (tester) async {
        await pumpPage(tester);

        await tester.tap(find.text(en.onboardingUseLocation));
        await tester.pump();

        verify(cubit.useMyLocation).called(1);
      });

      testWidgets('shows the primary button loading and keeps the secondary '
          'enabled while requesting location', (tester) async {
        await pumpPage(tester);

        states.add(const OnboardingState.requestingLocation());
        await tester.pump();

        expect(button(tester, en.onboardingUseLocation).isLoading, isTrue);
        expect(button(tester, en.onboardingSearchInstead).onPressed, isNotNull);
        expect(button(tester, en.onboardingSearchInstead).isLoading, isFalse);
      });

      testWidgets('stops loading when the request goes back to idle', (
        tester,
      ) async {
        await pumpPage(tester);
        states.add(const OnboardingState.requestingLocation());
        await tester.pump();

        await emit(tester, const OnboardingState.idle());

        expect(button(tester, en.onboardingUseLocation).isLoading, isFalse);
        expect(find.byType(LocationAccessSheet), findsNothing);
      });
    });

    group('search a city', () {
      testWidgets(
        'opens search to pick a home city when the secondary button is tapped',
        (tester) async {
          await pumpPage(tester);

          await tester.tap(find.text(en.onboardingSearchInstead));
          await tester.pumpAndSettle();

          expect(pushedRoute().args?.purpose, SearchPurpose.pickHomeCity);
          verifyNever(cubit.useMyLocation);
        },
      );

      testWidgets('hands the picked city to the cubit', (tester) async {
        when(() => router.push<City>(any())).thenAnswer((_) async => pune);
        await pumpPage(tester);

        await tester.tap(find.text(en.onboardingSearchInstead));
        await tester.pumpAndSettle();

        verify(() => cubit.homeCityPicked(pune)).called(1);
        verifyNever(cubit.useMyLocation);
      });

      testWidgets('does nothing when search returns no city', (tester) async {
        await pumpPage(tester);

        await tester.tap(find.text(en.onboardingSearchInstead));
        await tester.pumpAndSettle();

        verifyNever(() => cubit.homeCityPicked(any()));
        expect(completeCalls, 0);
      });
    });

    group('location blocked', () {
      const permanentlyDenied = OnboardingState.locationBlocked(
        Failure.locationPermanentlyDenied(),
      );
      const servicesOff = OnboardingState.locationBlocked(
        Failure.locationServiceDisabled(),
      );

      testWidgets(
        'opens the sheet with the permanently-denied copy when location is '
        'blocked',
        (tester) async {
          await pumpPage(tester);

          await emit(tester, permanentlyDenied);

          expect(find.byType(LocationAccessSheet), findsOneWidget);
          expect(
            find.text(en.errorLocationPermanentlyDeniedTitle),
            findsOneWidget,
          );
          expect(find.text(en.openSettings), findsOneWidget);
        },
      );

      testWidgets('opens app settings from the sheet', (tester) async {
        await pumpPage(tester);
        await emit(tester, permanentlyDenied);

        await tester.tap(find.text(en.openSettings));
        await tester.pumpAndSettle();

        verify(cubit.openAppSettings).called(1);
        expect(find.byType(LocationAccessSheet), findsNothing);
      });

      testWidgets('opens search from the sheet', (tester) async {
        when(() => router.push<City>(any())).thenAnswer((_) async => pune);
        await pumpPage(tester);
        await emit(tester, permanentlyDenied);

        await tester.tap(find.text(en.searchCity));
        await tester.pumpAndSettle();

        expect(pushedRoute().args?.purpose, SearchPurpose.pickHomeCity);
        verify(() => cubit.homeCityPicked(pune)).called(1);
      });

      testWidgets('opens the sheet with the services-off copy', (tester) async {
        await pumpPage(tester);

        await emit(tester, servicesOff);

        expect(find.text(en.errorLocationServiceDisabledTitle), findsOneWidget);
        expect(find.text(en.turnOnLocation), findsOneWidget);
      });

      testWidgets('opens location settings from the sheet', (tester) async {
        await pumpPage(tester);
        await emit(tester, servicesOff);

        await tester.tap(find.text(en.turnOnLocation));
        await tester.pumpAndSettle();

        verify(cubit.openLocationSettings).called(1);
      });

      testWidgets('does nothing when the sheet is dismissed', (tester) async {
        await pumpPage(tester);
        await emit(tester, permanentlyDenied);

        await tester.tapAt(const Offset(10, 10));
        await tester.pumpAndSettle();

        expect(find.byType(LocationAccessSheet), findsNothing);
        verifyNever(cubit.openAppSettings);
        verifyNever(cubit.openLocationSettings);
        verifyNever(() => cubit.homeCityPicked(any()));
        verifyNever(() => router.push<City>(any()));
      });

      testWidgets('opens the sheet fully after one frame when animations are '
          'disabled', (tester) async {
        await pumpPage(tester, disableAnimations: true);

        states.add(permanentlyDenied);
        await tester.pump();
        await tester.pump();
        final firstFrame = tester.getTopLeft(find.byType(LocationAccessSheet));
        await tester.pumpAndSettle();

        expect(tester.getTopLeft(find.byType(LocationAccessSheet)), firstFrame);
      });
    });

    group('completion', () {
      testWidgets(
        'calls onComplete once when onboarding completes, even after a rebuild',
        (tester) async {
          await pumpPage(tester);

          await emit(tester, const OnboardingState.completed());
          expect(completeCalls, 1);

          await pumpPage(tester, theme: AppTheme.dark(), textScale: 1.3);
          await tester.pumpAndSettle();

          expect(completeCalls, 1);
        },
      );
    });

    group('layout', () {
      testWidgets(
        'fits a 390 × 844 phone at text scale 1.0 without scrolling',
        (tester) async {
          await pumpPage(tester, size: const Size(390, 844));

          expect(tester.takeException(), isNull);
          expect(
            tester
                .state<ScrollableState>(pageScrollable())
                .position
                .maxScrollExtent,
            0,
          );
        },
      );

      const cases = [
        (Size(390, 844), 1.3),
        (Size(390, 844), 1.6),
        (Size(390, 844), 2.0),
        (Size(320, 568), 2.0),
      ];
      for (final (size, scale) in cases) {
        testWidgets(
          'does not overflow and both buttons can be scrolled into view at '
          'text scale $scale on $size',
          (tester) async {
            await pumpPage(tester, size: size, textScale: scale);
            expect(tester.takeException(), isNull);

            await tester.scrollUntilVisible(
              find.text(en.onboardingUseLocation),
              100,
              scrollable: pageScrollable(),
            );
            await tester.scrollUntilVisible(
              find.text(en.onboardingSearchInstead),
              100,
              scrollable: pageScrollable(),
            );

            expect(tester.takeException(), isNull);
          },
        );
      }

      for (final width in const [700.0, 1194.0]) {
        testWidgets(
          'keeps the content at most 640 wide and centred at $width',
          (tester) async {
            await pumpPage(tester, size: Size(width, 834));

            final scrollView = find.descendant(
              of: find.byType(OnboardingPage),
              matching: find.byType(CustomScrollView),
            );
            final rect = tester.getRect(scrollView);
            expect(
              rect.width,
              lessThanOrEqualTo(AppBreakpoints.maxContentWidth),
            );
            expect(rect.center.dx, width / 2);
          },
        );
      }
    });
  });
}

/// The illustration panel, found by its clear-day [tints] colour.
Finder _tintedPanel(ConditionColors tints) => find.byWidgetPredicate(
  (widget) => switch (widget) {
    DecoratedBox(decoration: BoxDecoration(:final color)) =>
      color == tints.clearDay.container,
    _ => false,
  },
);
