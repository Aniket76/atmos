import 'package:flutter/material.dart';
import 'package:weather_app/app/theme/app_theme.dart';
import 'package:weather_app/app/theme/tokens/app_durations.dart';
import 'package:weather_app/core/config/app_config.dart';
import 'package:weather_app/core/l10n/l10n.dart';

/// Root widget.
///
/// Uses the Atmos light and dark themes and the English and Hindi strings.
/// Theme and language follow the system until `AppSettingsCubit` owns them
/// (Phase 4); the router and main shell arrive in Phase 4 too.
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
      // `locale` stays null so the device language picks en or hi; anything
      // else falls back to en, the first supported locale.
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: const Scaffold(),
    );
  }
}
