import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:weather_app/core/error/failures.dart';
import 'package:weather_app/core/error/result.dart';
import 'package:weather_app/features/location/domain/entities/city.dart';
import 'package:weather_app/features/location/domain/usecases/open_app_settings_use_case.dart';
import 'package:weather_app/features/location/domain/usecases/open_location_settings_use_case.dart';
import 'package:weather_app/features/location/domain/usecases/request_location_permission_use_case.dart';
import 'package:weather_app/features/onboarding/domain/usecases/complete_onboarding_use_case.dart';
import 'package:weather_app/features/onboarding/presentation/cubit/onboarding_cubit.dart';
import 'package:weather_app/features/onboarding/presentation/cubit/onboarding_state.dart';
import 'package:weather_app/features/settings/domain/usecases/set_home_city_use_case.dart';

class _MockRequestLocationPermission extends Mock
    implements RequestLocationPermission;

class _MockCompleteOnboarding extends Mock implements CompleteOnboarding;

class _MockSetHomeCity extends Mock implements SetHomeCity;

class _MockOpenAppSettings extends Mock implements OpenAppSettings;

class _MockOpenLocationSettings extends Mock implements OpenLocationSettings;

void main() {
  const pune = City(
    name: 'Pune',
    state: 'Maharashtra',
    country: 'IN',
    lat: 18.52,
    lon: 73.86,
  );
  const ok = Result<void>.success(null);
  const blockedForever = OnboardingState.locationBlocked(
    Failure.locationPermanentlyDenied(),
  );

  late _MockRequestLocationPermission requestLocationPermission;
  late _MockCompleteOnboarding completeOnboarding;
  late _MockSetHomeCity setHomeCity;
  late _MockOpenAppSettings openAppSettings;
  late _MockOpenLocationSettings openLocationSettings;

  setUpAll(() => registerFallbackValue(pune));

  setUp(() {
    requestLocationPermission = _MockRequestLocationPermission();
    completeOnboarding = _MockCompleteOnboarding();
    setHomeCity = _MockSetHomeCity();
    openAppSettings = _MockOpenAppSettings();
    openLocationSettings = _MockOpenLocationSettings();

    when(completeOnboarding.call).thenAnswer((_) async => ok);
    when(() => setHomeCity(any())).thenAnswer((_) async => ok);
  });

  OnboardingCubit build() => OnboardingCubit(
    requestLocationPermission,
    completeOnboarding,
    setHomeCity,
    openAppSettings,
    openLocationSettings,
  );

  void stubRequest(Result<void> result) =>
      when(requestLocationPermission.call).thenAnswer((_) async => result);

  group('OnboardingCubit', () {
    test('starts idle', () async {
      final cubit = build();

      expect(cubit.state, const OnboardingState.idle());
      await cubit.close();
    });

    group('useMyLocation', () {
      blocTest<OnboardingCubit, OnboardingState>(
        'emits [requestingLocation, completed] and completes onboarding when '
        'permission is granted',
        setUp: () => stubRequest(ok),
        build: build,
        act: (cubit) => cubit.useMyLocation(),
        expect: () => const [
          OnboardingState.requestingLocation(),
          OnboardingState.completed(),
        ],
        verify: (_) {
          verify(completeOnboarding.call).called(1);
          verifyNever(() => setHomeCity(any()));
        },
      );

      blocTest<OnboardingCubit, OnboardingState>(
        'still completes when saving onboarding fails',
        setUp: () {
          stubRequest(ok);
          when(completeOnboarding.call)
              .thenAnswer((_) async => const Result<void>.err(Failure.cache()));
        },
        build: build,
        act: (cubit) => cubit.useMyLocation(),
        expect: () => const [
          OnboardingState.requestingLocation(),
          OnboardingState.completed(),
        ],
      );

      blocTest<OnboardingCubit, OnboardingState>(
        'emits [requestingLocation, idle] when permission is denied',
        setUp: () => stubRequest(
          const Result<void>.err(Failure.locationPermissionDenied()),
        ),
        build: build,
        act: (cubit) => cubit.useMyLocation(),
        expect: () => const [
          OnboardingState.requestingLocation(),
          OnboardingState.idle(),
        ],
        verify: (_) => verifyNever(completeOnboarding.call),
      );

      blocTest<OnboardingCubit, OnboardingState>(
        'emits [requestingLocation, locationBlocked] when permission is '
        'denied forever',
        setUp: () => stubRequest(
          const Result<void>.err(Failure.locationPermanentlyDenied()),
        ),
        build: build,
        act: (cubit) => cubit.useMyLocation(),
        expect: () => const [
          OnboardingState.requestingLocation(),
          blockedForever,
        ],
        verify: (_) => verifyNever(completeOnboarding.call),
      );

      blocTest<OnboardingCubit, OnboardingState>(
        'emits [requestingLocation, locationBlocked] when location services '
        'are off',
        setUp: () => stubRequest(
          const Result<void>.err(Failure.locationServiceDisabled()),
        ),
        build: build,
        act: (cubit) => cubit.useMyLocation(),
        expect: () => const [
          OnboardingState.requestingLocation(),
          OnboardingState.locationBlocked(Failure.locationServiceDisabled()),
        ],
      );

      blocTest<OnboardingCubit, OnboardingState>(
        'emits [requestingLocation, idle] when the permission request fails '
        'unexpectedly',
        setUp: () => stubRequest(const Result<void>.err(Failure.unknown())),
        build: build,
        act: (cubit) => cubit.useMyLocation(),
        expect: () => const [
          OnboardingState.requestingLocation(),
          OnboardingState.idle(),
        ],
      );

      blocTest<OnboardingCubit, OnboardingState>(
        'asks again on a later tap after a denial',
        setUp: () => stubRequest(
          const Result<void>.err(Failure.locationPermissionDenied()),
        ),
        build: build,
        seed: () => const OnboardingState.idle(),
        act: (cubit) async {
          await cubit.useMyLocation();
          await cubit.useMyLocation();
        },
        expect: () => const [
          OnboardingState.requestingLocation(),
          OnboardingState.idle(),
          OnboardingState.requestingLocation(),
          OnboardingState.idle(),
        ],
        verify: (_) => verify(requestLocationPermission.call).called(2),
      );

      blocTest<OnboardingCubit, OnboardingState>(
        'passes through requestingLocation again when blocked twice in a row',
        setUp: () => stubRequest(
          const Result<void>.err(Failure.locationPermanentlyDenied()),
        ),
        build: build,
        seed: () => blockedForever,
        act: (cubit) => cubit.useMyLocation(),
        expect: () => const [
          OnboardingState.requestingLocation(),
          blockedForever,
        ],
      );

      blocTest<OnboardingCubit, OnboardingState>(
        'ignores useMyLocation while a request is running',
        build: build,
        seed: () => const OnboardingState.requestingLocation(),
        act: (cubit) => cubit.useMyLocation(),
        expect: () => const <OnboardingState>[],
        verify: (_) => verifyNever(requestLocationPermission.call),
      );

      blocTest<OnboardingCubit, OnboardingState>(
        'ignores useMyLocation once completed',
        build: build,
        seed: () => const OnboardingState.completed(),
        act: (cubit) => cubit.useMyLocation(),
        expect: () => const <OnboardingState>[],
        verify: (_) => verifyNever(requestLocationPermission.call),
      );
    });

    group('homeCityPicked', () {
      blocTest<OnboardingCubit, OnboardingState>(
        'emits [completed] and saves the home city when a city is picked',
        build: build,
        act: (cubit) => cubit.homeCityPicked(pune),
        expect: () => const [OnboardingState.completed()],
        verify: (_) =>
            verifyInOrder([() => setHomeCity(pune), completeOnboarding.call]),
      );

      blocTest<OnboardingCubit, OnboardingState>(
        'completes when a city is picked after location was blocked',
        build: build,
        seed: () => blockedForever,
        act: (cubit) => cubit.homeCityPicked(pune),
        expect: () => const [OnboardingState.completed()],
        verify: (_) => verify(() => setHomeCity(pune)).called(1),
      );

      blocTest<OnboardingCubit, OnboardingState>(
        'still completes when saving the home city fails',
        setUp: () => when(() => setHomeCity(any()))
            .thenAnswer((_) async => const Result<void>.err(Failure.cache())),
        build: build,
        act: (cubit) => cubit.homeCityPicked(pune),
        expect: () => const [OnboardingState.completed()],
        verify: (_) => verify(completeOnboarding.call).called(1),
      );

      blocTest<OnboardingCubit, OnboardingState>(
        'ignores a picked city once completed',
        build: build,
        seed: () => const OnboardingState.completed(),
        act: (cubit) => cubit.homeCityPicked(pune),
        expect: () => const <OnboardingState>[],
        verify: (_) {
          verifyNever(() => setHomeCity(any()));
          verifyNever(completeOnboarding.call);
        },
      );

      late Completer<Result<void>> request;
      blocTest<OnboardingCubit, OnboardingState>(
        'stays completed when a city is picked while the permission request '
        'runs',
        setUp: () {
          request = Completer<Result<void>>();
          when(requestLocationPermission.call)
              .thenAnswer((_) => request.future);
        },
        build: build,
        act: (cubit) async {
          final location = cubit.useMyLocation();
          await cubit.homeCityPicked(pune);
          request.complete(
            const Result<void>.err(Failure.locationPermissionDenied()),
          );
          await location;
        },
        expect: () => const [
          OnboardingState.requestingLocation(),
          OnboardingState.completed(),
        ],
        verify: (_) => verify(completeOnboarding.call).called(1),
      );
    });

    group('settings', () {
      blocTest<OnboardingCubit, OnboardingState>(
        'opens app settings without changing state',
        setUp: () =>
            when(openAppSettings.call)
                .thenAnswer((_) async => const Result<bool>.success(true)),
        build: build,
        act: (cubit) => cubit.openAppSettings(),
        expect: () => const <OnboardingState>[],
        verify: (_) => verify(openAppSettings.call).called(1),
      );

      blocTest<OnboardingCubit, OnboardingState>(
        'stays put when app settings fail to open',
        setUp: () => when(openAppSettings.call)
            .thenAnswer((_) async => const Result<bool>.err(Failure.unknown())),
        build: build,
        act: (cubit) => cubit.openAppSettings(),
        expect: () => const <OnboardingState>[],
      );

      blocTest<OnboardingCubit, OnboardingState>(
        'opens location settings without changing state',
        setUp: () =>
            when(openLocationSettings.call)
                .thenAnswer((_) async => const Result<bool>.success(true)),
        build: build,
        act: (cubit) => cubit.openLocationSettings(),
        expect: () => const <OnboardingState>[],
        verify: (_) => verify(openLocationSettings.call).called(1),
      );

      blocTest<OnboardingCubit, OnboardingState>(
        'stays put when location settings fail to open',
        setUp: () => when(openLocationSettings.call)
            .thenAnswer((_) async => const Result<bool>.err(Failure.unknown())),
        build: build,
        act: (cubit) => cubit.openLocationSettings(),
        expect: () => const <OnboardingState>[],
      );
    });
  });
}
