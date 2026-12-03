import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:talker_flutter/talker_flutter.dart';
import 'package:weather_app/app/theme/extensions/app_colors.dart';
import 'package:weather_app/app/theme/extensions/context_theme_x.dart';
import 'package:weather_app/core/l10n/l10n.dart';
import 'package:weather_app/core/monitoring/app_logger.dart';

/// The Talker log history (dev flavor, DESIGN.md §5.6, §6.10), with
/// TalkerScreen's own share, clear and filter actions.
///
/// TalkerScreen's built-in strings stay English (dev tool).
@RoutePage()
class LogsPage extends StatelessWidget {
  /// Creates the page.
  const new({super.key});

  // DESIGN.md §5.6: monospace log text; JetBrains Mono isn't bundled, so the
  // platform's monospace face is used.
  static const _logFontFamily = 'monospace';

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Theme(
      // TalkerScreen has no font option; its cards inherit from the text
      // theme. The app bar keeps the Atmos font (set separately).
      data: theme.copyWith(
        textTheme: theme.textTheme.apply(fontFamily: _logFontFamily),
      ),
      child: TalkerScreen(
        talker: context.read<AppLogger>().talker,
        appBarTitle: context.l10n.logs,
        theme: TalkerScreenTheme(
          backgroundColor: scheme.surface,
          cardColor: scheme.surfaceContainerLowest,
          textColor: scheme.onSurface,
          logColors: _logColors(scheme, context.colors),
        ),
      ),
    );
  }
}

// DESIGN.md §5.6: errors in danger, warnings in warning, HTTP and routes in
// primary, Bloc in success, debug in ink-muted.
Map<String, Color> _logColors(ColorScheme scheme, AppColors colors) => {
  TalkerKey.error: scheme.error,
  TalkerKey.critical: scheme.error,
  TalkerKey.exception: scheme.error,
  TalkerKey.httpError: scheme.error,
  TalkerKey.warning: colors.warning,
  TalkerKey.info: scheme.onSurface,
  TalkerKey.debug: scheme.onSurfaceVariant,
  TalkerKey.verbose: scheme.onSurfaceVariant,
  TalkerKey.httpRequest: scheme.primary,
  TalkerKey.httpResponse: scheme.primary,
  TalkerKey.route: scheme.primary,
  TalkerKey.blocEvent: colors.success,
  TalkerKey.blocTransition: colors.success,
  TalkerKey.blocCreate: colors.success,
  TalkerKey.blocClose: colors.success,
};
