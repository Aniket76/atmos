import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:weather_app/core/error/failures.dart';

part 'onboarding_state.freezed.dart';

/// Where the onboarding screen is in its flow.
@freezed
sealed class OnboardingState with _$OnboardingState {
  /// Waiting for the user to pick a path.
  const factory idle() = OnboardingIdle;

  /// Checking location services and showing the permission prompt.
  const factory requestingLocation() = OnboardingRequestingLocation;

  /// Location can't be used until the user changes a system setting.
  ///
  /// [failure] is always `LocationPermanentlyDeniedFailure` or
  /// `LocationServiceDisabledFailure`.
  const factory locationBlocked(Failure failure) = OnboardingLocationBlocked;

  /// Onboarding is finished; the app moves on to the main shell.
  const factory completed() = OnboardingCompleted;
}
