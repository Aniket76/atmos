import 'dart:async';

import 'package:auto_route/auto_route.dart';
import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:weather_app/app/theme/app_theme.dart';
import 'package:weather_app/core/di/injection.dart';
import 'package:weather_app/core/error/failures.dart';
import 'package:weather_app/features/connectivity/presentation/cubit/connectivity_state.dart';
import 'package:weather_app/features/onboarding/presentation/cubit/onboarding_cubit.dart';
import 'package:weather_app/features/onboarding/presentation/cubit/onboarding_state.dart';
import 'package:weather_app/features/onboarding/presentation/pages/onboarding_page.dart';

import '../helpers/a11y.dart';
import '../helpers/pump_app.dart';

class _MockOnboardingCubit extends MockCubit<OnboardingState>
    implements OnboardingCubit;

class _MockStackRouter extends Mock implements StackRouter;

void main() {
  late _MockOnboardingCubit cubit;
  late StreamController<OnboardingState> states;

  setUp(() {
    cubit = _MockOnboardingCubit();
    states = StreamController<OnboardingState>.broadcast();
    whenListen(
      cubit,
      states.stream,
      initialState: const OnboardingState.idle(),
    );
    when(cubit.useMyLocation).thenAnswer((_) async {});
    getIt.registerFactory<OnboardingCubit>(() => cubit);
  });

  tearDown(() async {
    await states.close();
    await getIt.reset();
  });

  Future<void> pumpPage(
    WidgetTester tester, {
    required ThemeData theme,
    OnboardingState? state,
    ConnectivityState? connectivity,
    Size size = phone,
    double textScale = 1,
  }) async {
    setSurface(tester, size);
    await tester.pumpApp(
      StackRouterScope(
        controller: _MockStackRouter(),
        stateHash: 0,
        child: OnboardingPage(onComplete: () {}),
      ),
      theme: theme,
      textScale: textScale,
      connectivity: connectivity,
    );
    if (state != null) {
      states.add(state);
    }
    // The loading button's spinner never settles.
    if (state is OnboardingRequestingLocation) {
      await tester.pump(const Duration(seconds: 1));
    } else {
      await tester.pumpAndSettle();
    }
  }

  final cases = <String, OnboardingState>{
    'idle': const OnboardingState.idle(),
    'requesting location': const OnboardingState.requestingLocation(),
    'permission permanently denied': const OnboardingState.locationBlocked(
      Failure.locationPermanentlyDenied(),
    ),
    'location services off': const OnboardingState.locationBlocked(
      Failure.locationServiceDisabled(),
    ),
  };

  group('Onboarding accessibility', () {
    for (final theme in {
      'light': AppTheme.light,
      'dark': AppTheme.dark,
    }.entries) {
      for (final entry in cases.entries) {
        testWidgets(
          '${entry.key} meets the tap target, label and contrast guidelines '
          '(${theme.key}, ${phone.width})',
          (tester) async {
            await pumpPage(tester, theme: theme.value(), state: entry.value);

            await expectAccessible(tester);
          },
        );
      }

      testWidgets(
        'idle meets the guidelines under the offline strip (${theme.key})',
        (tester) async {
          await pumpPage(
            tester,
            theme: theme.value(),
            connectivity: const ConnectivityState.offline(),
          );

          await expectAccessible(tester);
        },
      );
    }

    for (final (size, scale) in textScaleSweep) {
      testWidgets(
        'idle does not overflow at text scale $scale on ${size.width}',
        (tester) async {
          await pumpPage(
            tester,
            theme: AppTheme.light(),
            size: size,
            textScale: scale,
          );

          expect(tester.takeException(), isNull);
        },
      );
    }
  });
}
