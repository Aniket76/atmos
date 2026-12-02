import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';

/// The app's main shell: Home, Favorites and Settings tabs.
///
/// Placeholder until Phase 4 builds `AdaptiveScaffold` and the tab routes
/// (DESIGN.md §6.3). It exists now so the router's start-up routes are final.
@RoutePage()
class MainShellPage extends StatelessWidget {
  /// Creates the main shell.
  const new({super.key});

  @override
  Widget build(BuildContext context) => const Scaffold();
}
