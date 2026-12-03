import 'package:flutter/material.dart';
import 'package:weather_app/app/theme/extensions/context_theme_x.dart';
import 'package:weather_app/app/theme/tokens/app_spacing.dart';
import 'package:weather_app/core/error/failures.dart';
import 'package:weather_app/core/l10n/l10n.dart';
import 'package:weather_app/core/widgets/app_button.dart';
import 'package:weather_app/core/widgets/error_action.dart';
import 'package:weather_app/core/widgets/failure_copy.dart';

/// Opens a [LocationAccessSheet] for [failure] and completes with the action
/// the user picked, or null if the sheet was dismissed.
///
/// [failure] must be `LocationPermanentlyDeniedFailure` or
/// `LocationServiceDisabledFailure`: the two cases only a system setting can
/// fix.
Future<ErrorAction?> showLocationAccessSheet(
  BuildContext context, {
  required Failure failure,
}) {
  assert(_needsSystemSettings(failure), 'Not a blocked-location failure');
  return showModalBottomSheet<ErrorAction>(
    context: context,
    // Lets the sheet grow past half the screen at large text scales.
    isScrollControlled: true,
    useSafeArea: true,
    sheetAnimationStyle: MediaQuery.disableAnimationsOf(context)
        ? AnimationStyle.noAnimation
        : null,
    builder: (_) => LocationAccessSheet(failure: failure),
  );
}

bool _needsSystemSettings(Failure failure) => switch (failure) {
  LocationPermanentlyDeniedFailure() ||
  LocationServiceDisabledFailure() => true,
  NetworkFailure() ||
  ServerFailure() ||
  UnauthorizedFailure() ||
  NotFoundFailure() ||
  RateLimitFailure() ||
  CacheFailure() ||
  LocationPermissionDeniedFailure() ||
  UnknownFailure() => false,
};

/// Explains why location can't be used and offers the way out: system
/// settings, or searching for a city (DESIGN.md §6.2).
///
/// Shared by onboarding and Home (F3), so it lives in core.
///
/// The copy and actions come from [FailureCopy], so they match the same
/// failure shown by `AppErrorView`. Shape, colour, scrim and drag handle come
/// from the bottom-sheet theme. Open it with [showLocationAccessSheet].
class LocationAccessSheet extends StatelessWidget {
  /// Creates the sheet's content for [failure].
  const new({required this.failure, super.key});

  /// Diameter of the circle behind the icon (the design canvas).
  static const double iconWellSize = 72;

  /// Size of the icon in the circle (the design canvas).
  static const double iconSize = 36;

  /// Why location can't be used.
  final Failure failure;

  @override
  Widget build(BuildContext context) {
    final copy = FailureCopy.of(failure, context.l10n);
    final secondary = copy.secondary;

    return SafeArea(
      top: false,
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.s6,
          0,
          AppSpacing.s6,
          AppSpacing.s6,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _IconWell(icon: copy.icon),
            const SizedBox(height: AppSpacing.s4),
            Semantics(
              header: true,
              child: Text(
                copy.title,
                style: context.text.titleLarge,
                textAlign: TextAlign.center,
              ),
            ),
            const SizedBox(height: AppSpacing.s2),
            Text(
              copy.body,
              style: context.text.bodyMedium?.copyWith(
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: AppSpacing.s6),
            _SheetButton.primary(action: copy.primary),
            if (secondary != null) ...[
              const SizedBox(height: AppSpacing.s3),
              _SheetButton.secondary(action: secondary),
            ],
          ],
        ),
      ),
    );
  }
}

/// The decorative circle with the failure icon.
class _IconWell extends StatelessWidget {
  const new({required this.icon});

  final IconData icon;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return ExcludeSemantics(
      child: Center(
        child: SizedBox.square(
          dimension: LocationAccessSheet.iconWellSize,
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: colors.surfaceContainer,
              shape: BoxShape.circle,
            ),
            child: Icon(
              icon,
              size: LocationAccessSheet.iconSize,
              color: colors.onSurfaceVariant,
            ),
          ),
        ),
      ),
    );
  }
}

/// A full-width sheet button that closes the sheet with its action.
class _SheetButton extends StatelessWidget {
  const new primary({required this.action}) : _isPrimary = true;

  const new secondary({required this.action}) : _isPrimary = false;

  final FailureCopyAction action;
  final bool _isPrimary;

  @override
  Widget build(BuildContext context) {
    // The sheet is a modal route, not an auto_route page, so it closes
    // through its own Navigator, as `OptionSheet` does.
    void close() => Navigator.of(context).pop(action.action);

    return _isPrimary
        ? AppButton.primary(
            label: action.label,
            onPressed: close,
            expanded: true,
          )
        : AppButton.secondary(
            label: action.label,
            onPressed: close,
            expanded: true,
          );
  }
}
