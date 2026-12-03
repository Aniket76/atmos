import 'package:flutter/material.dart';
import 'package:weather_app/core/error/failures.dart';
import 'package:weather_app/core/l10n/l10n.dart';
import 'package:weather_app/core/widgets/error_action.dart';
import 'package:weather_app/core/widgets/failure_context.dart';

/// A button's label and the [ErrorAction] it stands for.
typedef FailureCopyAction = ({String label, ErrorAction action});

/// The copy and buttons for one [Failure].
///
/// The **one place** a [Failure] becomes user copy (DESIGN.md §8.3).
/// `AppErrorView` and the onboarding location sheet both read it, so the same
/// failure always reads the same wherever it is shown. A [FailureContext] only
/// swaps the wording that names the screen's subject (the weather, or a
/// search); the mapping itself stays here.
@immutable
class FailureCopy {
  /// Creates the copy for one failure.
  const new({
    required this.icon,
    required this.title,
    required this.body,
    required this.primary,
    this.secondary,
    this.devHint,
  });

  /// The §8.3 table as an exhaustive switch: a new [Failure] case is a
  /// compile error here until it has copy.
  factory of(
    Failure failure,
    AppLocalizations l10n, {
    FailureContext context = FailureContext.weather,
  }) {
    final retry = (label: l10n.retry, action: ErrorAction.retry);
    final searchCity = (label: l10n.searchCity, action: ErrorAction.search);
    final generic = FailureCopy(
      icon: Icons.cloud_off_rounded,
      title: l10n.errorGenericTitle,
      body: switch (context) {
        FailureContext.weather => l10n.errorGenericBody,
        FailureContext.search => l10n.searchErrorBody,
      },
      primary: retry,
    );
    final (networkTitle, networkBody) = switch (context) {
      FailureContext.weather => (l10n.errorNetworkTitle, l10n.errorNetworkBody),
      FailureContext.search => (
        l10n.searchOfflineTitle,
        l10n.searchOfflineBody,
      ),
    };

    return switch (failure) {
      NetworkFailure() => FailureCopy(
        icon: Icons.cloud_off_rounded,
        title: networkTitle,
        body: networkBody,
        primary: retry,
      ),
      UnauthorizedFailure() => FailureCopy(
        icon: Icons.cloud_off_rounded,
        title: l10n.errorUnauthorizedTitle,
        body: l10n.errorUnauthorizedBody,
        primary: retry,
        devHint: l10n.errorUnauthorizedDevHint,
      ),
      NotFoundFailure() => FailureCopy(
        icon: Icons.search_off_rounded,
        title: l10n.errorNotFoundTitle,
        body: l10n.errorNotFoundBody,
        primary: (label: l10n.searchAgain, action: ErrorAction.search),
      ),
      RateLimitFailure() => FailureCopy(
        icon: Icons.cloud_off_rounded,
        title: l10n.errorRateLimitTitle,
        body: l10n.errorRateLimitBody,
        primary: retry,
      ),
      ServerFailure() || UnknownFailure() || CacheFailure() => generic,
      LocationPermissionDeniedFailure() => FailureCopy(
        icon: Icons.location_off_rounded,
        title: l10n.errorLocationPermissionDeniedTitle,
        body: l10n.errorLocationPermissionDeniedBody,
        primary: (
          label: l10n.allowLocation,
          action: ErrorAction.requestLocationPermission,
        ),
        secondary: searchCity,
      ),
      LocationPermanentlyDeniedFailure() => FailureCopy(
        icon: Icons.location_off_rounded,
        title: l10n.errorLocationPermanentlyDeniedTitle,
        body: l10n.errorLocationPermanentlyDeniedBody,
        primary: (
          label: l10n.openSettings,
          action: ErrorAction.openAppSettings,
        ),
        secondary: searchCity,
      ),
      LocationServiceDisabledFailure() => FailureCopy(
        icon: Icons.location_off_rounded,
        title: l10n.errorLocationServiceDisabledTitle,
        body: l10n.errorLocationServiceDisabledBody,
        primary: (
          label: l10n.turnOnLocation,
          action: ErrorAction.enableLocationService,
        ),
        secondary: searchCity,
      ),
    };
  }

  /// The icon shown above the title.
  final IconData icon;

  /// The headline.
  final String title;

  /// What happened and what the user can do.
  final String body;

  /// The main button.
  final FailureCopyAction primary;

  /// The second button, or null when there is only one.
  final FailureCopyAction? secondary;

  /// A setup hint shown only in the dev flavor, or null.
  final String? devHint;
}
