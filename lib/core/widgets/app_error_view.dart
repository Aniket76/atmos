import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:weather_app/core/config/app_config.dart';
import 'package:weather_app/core/error/failures.dart';
import 'package:weather_app/core/l10n/l10n.dart';
import 'package:weather_app/core/widgets/empty_state_view.dart';
import 'package:weather_app/core/widgets/error_action.dart';

/// The error state of a data view (DESIGN.md §5.1).
///
/// This is the **one place** a [Failure] becomes user copy (DESIGN.md §8.3).
/// It picks the icon, title, body and buttons; the screen decides what each
/// [ErrorAction] does. In the dev flavor, failures with a known setup cause
/// add a hint (for example the API key for a 401).
class AppErrorView extends StatelessWidget {
  /// Creates an error view for [failure].
  const new({required this.failure, required this.onAction, super.key});

  /// Why the data couldn't be shown.
  final Failure failure;

  /// Called with the action behind the button the user tapped.
  final ValueChanged<ErrorAction> onAction;

  @override
  Widget build(BuildContext context) {
    final copy = _ErrorCopy.of(failure, context.l10n);
    final isDev = context.read<AppConfig>().flavor.isDev;
    final secondary = copy.secondary;

    return EmptyStateView(
      icon: copy.icon,
      title: copy.title,
      body: copy.body,
      hint: isDev ? copy.devHint : null,
      primaryAction: (
        label: copy.primary.label,
        onPressed: () => onAction(copy.primary.action),
      ),
      secondaryAction: secondary == null
          ? null
          : (
              label: secondary.label,
              onPressed: () => onAction(secondary.action),
            ),
    );
  }
}

typedef _Button = ({String label, ErrorAction action});

/// The copy and buttons for one failure.
class _ErrorCopy {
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
  factory of(Failure failure, AppLocalizations l10n) {
    final retry = (label: l10n.retry, action: ErrorAction.retry);
    final searchCity = (label: l10n.searchCity, action: ErrorAction.search);
    final generic = _ErrorCopy(
      icon: Icons.cloud_off_rounded,
      title: l10n.errorGenericTitle,
      body: l10n.errorGenericBody,
      primary: retry,
    );

    return switch (failure) {
      NetworkFailure() => _ErrorCopy(
        icon: Icons.cloud_off_rounded,
        title: l10n.errorNetworkTitle,
        body: l10n.errorNetworkBody,
        primary: retry,
      ),
      UnauthorizedFailure() => _ErrorCopy(
        icon: Icons.cloud_off_rounded,
        title: l10n.errorUnauthorizedTitle,
        body: l10n.errorUnauthorizedBody,
        primary: retry,
        devHint: l10n.errorUnauthorizedDevHint,
      ),
      NotFoundFailure() => _ErrorCopy(
        icon: Icons.search_off_rounded,
        title: l10n.errorNotFoundTitle,
        body: l10n.errorNotFoundBody,
        primary: (label: l10n.searchAgain, action: ErrorAction.search),
      ),
      RateLimitFailure() => _ErrorCopy(
        icon: Icons.cloud_off_rounded,
        title: l10n.errorRateLimitTitle,
        body: l10n.errorRateLimitBody,
        primary: retry,
      ),
      ServerFailure() || UnknownFailure() || CacheFailure() => generic,
      LocationPermissionDeniedFailure() => _ErrorCopy(
        icon: Icons.location_off_rounded,
        title: l10n.errorLocationPermissionDeniedTitle,
        body: l10n.errorLocationPermissionDeniedBody,
        primary: (
          label: l10n.allowLocation,
          action: ErrorAction.requestLocationPermission,
        ),
        secondary: searchCity,
      ),
      LocationPermanentlyDeniedFailure() => _ErrorCopy(
        icon: Icons.location_off_rounded,
        title: l10n.errorLocationPermanentlyDeniedTitle,
        body: l10n.errorLocationPermanentlyDeniedBody,
        primary: (
          label: l10n.openSettings,
          action: ErrorAction.openAppSettings,
        ),
        secondary: searchCity,
      ),
      LocationServiceDisabledFailure() => _ErrorCopy(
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

  final IconData icon;
  final String title;
  final String body;
  final _Button primary;
  final _Button? secondary;
  final String? devHint;
}
