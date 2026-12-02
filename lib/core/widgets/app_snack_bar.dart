import 'package:flutter/material.dart';
import 'package:weather_app/app/theme/tokens/app_durations.dart';

/// Shows an Atmos snackbar (DESIGN.md §5.1) and returns its controller.
///
/// Floating, `radius-md` and inverse colours come from the snackbar theme.
/// It stays 4 s, or 6 s with an action. Any snackbar already showing is
/// replaced rather than queued, so repeated feedback (for example the
/// favourites limit) doesn't pile up. Pass [actionLabel] and [onAction]
/// together, or neither.
ScaffoldFeatureController<SnackBar, SnackBarClosedReason> showAppSnackBar(
  BuildContext context,
  String message, {
  String? actionLabel,
  VoidCallback? onAction,
}) {
  assert(
    (actionLabel == null) == (onAction == null),
    'actionLabel and onAction go together',
  );
  final action = actionLabel != null && onAction != null
      ? SnackBarAction(label: actionLabel, onPressed: onAction)
      : null;

  final messenger = ScaffoldMessenger.of(context)..hideCurrentSnackBar();
  return messenger.showSnackBar(
    SnackBar(
      content: Text(message),
      action: action,
      duration: action == null
          ? AppDurations.snackBar
          : AppDurations.snackBarWithAction,
      // Flutter keeps a snackbar with an action until it's dismissed; Atmos
      // times it out after 6 s instead. Flutter still never times it out
      // while a screen reader is on, so the action stays reachable.
      persist: false,
    ),
  );
}
