import 'package:flutter/material.dart';
import 'package:weather_app/core/config/app_config.dart';

/// Root widget.
///
/// Phase 1 placeholder: theme and l10n arrive in Phase 2, the router and main
/// shell in Phase 4.
class App extends StatelessWidget {
  /// Creates the root widget for the given [config].
  const new({required this.config, super.key});

  /// Validated configuration for the running flavor. Passed down explicitly
  /// until DI owns it in Phase 2.
  final AppConfig config;

  @override
  Widget build(BuildContext context) {
    return const MaterialApp(
      debugShowCheckedModeBanner: false,
      home: Scaffold(),
    );
  }
}
