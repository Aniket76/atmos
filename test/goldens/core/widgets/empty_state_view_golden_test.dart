import 'dart:async';

import 'package:alchemist/alchemist.dart';
import 'package:flutter/material.dart';
import 'package:weather_app/app/theme/app_theme.dart';
import 'package:weather_app/core/widgets/empty_state_view.dart';

import '../../../helpers/golden_frame.dart';

// goldenTest only registers a test; its Future completes once that's done.
// main stays synchronous because the very_good test bundle calls it inside
// a synchronous group.
void main() {
  // The two empty states the screens use (DESIGN.md §5.4, §6.4). The copy
  // is inline because the feature keys arrive with their phases.
  const favorites = Scaffold(
    body: EmptyStateView(
      icon: Icons.star_rounded,
      title: 'No favourite cities yet',
      body: 'Save cities to check their weather at a glance.',
    ),
  );
  final noLocation = Scaffold(
    body: EmptyStateView(
      icon: Icons.location_off_rounded,
      title: 'Where should we look?',
      body: 'Turn on location or pick a city to see the forecast.',
      primaryAction: (label: 'Enable location', onPressed: () {}),
      secondaryAction: (label: 'Search a city', onPressed: () {}),
    ),
  );

  for (final (name, theme) in [
    ('light', AppTheme.light()),
    ('dark', AppTheme.dark()),
  ]) {
    unawaited(
      goldenTest(
        'EmptyStateView on a phone ($name)',
        fileName: 'empty_state_view_phone_$name',
        builder: () => GoldenTestGroup(
          columns: 2,
          children: [
            GoldenTestScenario(
              name: 'no actions',
              child: GoldenFrame(
                theme: theme,
                size: GoldenDevice.phone,
                child: favorites,
              ),
            ),
            GoldenTestScenario(
              name: 'primary and secondary',
              child: GoldenFrame(
                theme: theme,
                size: GoldenDevice.phone,
                child: noLocation,
              ),
            ),
          ],
        ),
      ),
    );

    unawaited(
      goldenTest(
        'EmptyStateView on a tablet ($name)',
        fileName: 'empty_state_view_tablet_$name',
        builder: () => GoldenTestGroup(
          children: [
            GoldenTestScenario(
              name: 'primary and secondary',
              child: GoldenFrame(
                theme: theme,
                size: GoldenDevice.tablet,
                child: noLocation,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
