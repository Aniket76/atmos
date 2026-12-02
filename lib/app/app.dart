import 'package:flutter/material.dart';
import 'package:weather_app/app/theme/app_theme.dart';
import 'package:weather_app/app/theme/tokens/app_durations.dart';
import 'package:weather_app/core/config/app_config.dart';

/// Root widget.
///
/// Uses the Atmos light and dark themes and follows the system setting until
/// `AppSettingsCubit` owns the theme mode (Phase 4). l10n arrives later in
/// Phase 2, the router and main shell in Phase 4.
class App extends StatelessWidget {
  /// Creates the root widget for the given [config].
  const new({required this.config, super.key});

  /// Validated configuration for the running flavor. `bootstrap.dart` passes
  /// the same instance it registered in DI, because widgets don't resolve
  /// from `getIt` outside `BlocProvider`.
  final AppConfig config;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light(),
      darkTheme: AppTheme.dark(),
      themeAnimationDuration: AppDurations.base,
      themeAnimationCurve: AppDurations.baseCurve,
      home: const Scaffold(),
    );
  }
}
