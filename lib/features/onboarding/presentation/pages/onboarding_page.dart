import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';

/// The first-launch screen that asks for location (F2).
///
/// Placeholder until F2 builds the screen (DESIGN.md §6.2). It exists now so
/// the router's start-up routes are final.
@RoutePage()
class OnboardingPage extends StatelessWidget {
  /// Creates the onboarding page.
  const new({super.key});

  @override
  Widget build(BuildContext context) => const Scaffold();
}
