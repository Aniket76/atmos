import 'package:bloc/bloc.dart';
import 'package:injectable/injectable.dart';
import 'package:weather_app/core/error/failures.dart';
import 'package:weather_app/core/error/result.dart';
import 'package:weather_app/features/location/domain/entities/city.dart';
import 'package:weather_app/features/location/domain/usecases/open_app_settings_use_case.dart';
import 'package:weather_app/features/location/domain/usecases/open_location_settings_use_case.dart';
import 'package:weather_app/features/location/domain/usecases/request_location_permission_use_case.dart';
import 'package:weather_app/features/onboarding/domain/usecases/complete_onboarding_use_case.dart';
import 'package:weather_app/features/onboarding/presentation/cubit/onboarding_state.dart';
import 'package:weather_app/features/settings/domain/usecases/set_home_city_use_case.dart';

/// Drives the onboarding screen (F2): location access or a picked home city,
/// then onboarding is marked complete.
@injectable
class OnboardingCubit extends Cubit<OnboardingState> {
  /// Creates the cubit on its use cases, starting idle.
  new(
    this._requestLocationPermission,
    this._completeOnboarding,
    this._setHomeCity,
    this._openAppSettings,
    this._openLocationSettings,
  ) : super(const OnboardingState.idle());

  final RequestLocationPermission _requestLocationPermission;
  final CompleteOnboarding _completeOnboarding;
  final SetHomeCity _setHomeCity;
  final OpenAppSettings _openAppSettings;
  final OpenLocationSettings _openLocationSettings;

  bool get _isCompleted => switch (state) {
    OnboardingCompleted() => true,
    OnboardingIdle() ||
    OnboardingRequestingLocation() ||
    OnboardingLocationBlocked() => false,
  };

  /// Asks for location access, then completes onboarding if it is granted.
  ///
  /// Ignored while a request is already running or once onboarding is done,
  /// so a double tap never shows two prompts. A plain denial goes back to
  /// idle, so the next tap asks again. A blocked permission or services off
  /// shows the settings sheet. If saving the onboarding flag fails, onboarding
  /// still completes: the store keeps the value in memory for this session.
  Future<void> useMyLocation() async {
    switch (state) {
      case OnboardingRequestingLocation() || OnboardingCompleted():
        return;
      case OnboardingIdle() || OnboardingLocationBlocked():
        break;
    }
    emit(const OnboardingState.requestingLocation());

    final result = await _requestLocationPermission();
    // A city may have been picked from search while the prompt was open; that
    // already finished onboarding.
    if (_isCompleted) return;

    switch (result) {
      case Success():
        await _completeOnboarding();
        emit(const OnboardingState.completed());
      case Err(:final failure):
        emit(switch (failure) {
          LocationPermanentlyDeniedFailure() ||
          LocationServiceDisabledFailure() => OnboardingState.locationBlocked(
            failure,
          ),
          LocationPermissionDeniedFailure() ||
          NetworkFailure() ||
          ServerFailure() ||
          UnauthorizedFailure() ||
          NotFoundFailure() ||
          RateLimitFailure() ||
          CacheFailure() ||
          UnknownFailure() => const OnboardingState.idle(),
        });
    }
  }

  /// Saves [city] as the home city, then completes onboarding.
  ///
  /// Search only returns the city; saving it is the caller's job. Write
  /// failures still complete, because the store keeps both values in memory
  /// for this session.
  Future<void> homeCityPicked(City city) async {
    if (_isCompleted) return;
    await _setHomeCity(city);
    await _completeOnboarding();
    emit(const OnboardingState.completed());
  }

  /// Opens this app's page in system settings. The state doesn't change:
  /// the user comes back to the same screen and taps again.
  Future<void> openAppSettings() async {
    await _openAppSettings();
  }

  /// Opens the system location settings. The state doesn't change: the user
  /// comes back to the same screen and taps again.
  Future<void> openLocationSettings() async {
    await _openLocationSettings();
  }
}
