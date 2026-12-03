import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:weather_app/core/config/app_config.dart';
import 'package:weather_app/core/error/failures.dart';
import 'package:weather_app/core/l10n/l10n.dart';
import 'package:weather_app/core/widgets/empty_state_view.dart';
import 'package:weather_app/core/widgets/error_action.dart';
import 'package:weather_app/core/widgets/failure_context.dart';
import 'package:weather_app/core/widgets/failure_copy.dart';

/// The error state of a data view (DESIGN.md §5.1).
///
/// The icon, title, body and buttons come from [FailureCopy]; the screen
/// decides what each [ErrorAction] does. In the dev flavor, failures with a
/// known setup cause add a hint (for example the API key for a 401).
class AppErrorView extends StatelessWidget {
  /// Creates an error view for [failure].
  const new({
    required this.failure,
    required this.onAction,
    this.failureContext = FailureContext.weather,
    super.key,
  });

  /// Why the data couldn't be shown.
  final Failure failure;

  /// Called with the action behind the button the user tapped.
  final ValueChanged<ErrorAction> onAction;

  /// Which screen the error is on; picks wording that fits it. Named
  /// `failureContext` because `context` would clash with `build`'s.
  final FailureContext failureContext;

  @override
  Widget build(BuildContext context) {
    final copy = FailureCopy.of(failure, context.l10n, context: failureContext);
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
