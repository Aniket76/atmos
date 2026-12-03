import 'dart:async';

import 'package:alchemist/alchemist.dart';
import 'package:flutter/material.dart';
import 'package:weather_app/app/theme/app_theme.dart';
import 'package:weather_app/app/theme/tokens/app_spacing.dart';
import 'package:weather_app/features/settings/presentation/widgets/settings_tile.dart';

import '../../../../helpers/golden_frame.dart';

// goldenTest only registers a test; main stays synchronous because the
// very_good test bundle calls it inside a synchronous group.
void main() {
  Widget frame(ThemeData theme, Widget tile) => GoldenFrame(
    theme: theme,
    size: Size(GoldenDevice.phone.width, 110),
    child: Scaffold(
      body: Padding(
        padding: const EdgeInsets.all(AppSpacing.s4),
        child: Card(child: tile),
      ),
    ),
  );

  for (final (name, theme) in [
    ('light', AppTheme.light()),
    ('dark', AppTheme.dark()),
  ]) {
    unawaited(
      goldenTest(
        'SettingsTile ($name)',
        fileName: 'settings_tile_$name',
        builder: () => GoldenTestGroup(
          columns: 1,
          children: [
            GoldenTestScenario(
              name: 'value + chevron',
              child: frame(
                theme,
                SettingsTile(
                  icon: Icons.thermostat_rounded,
                  label: 'Units',
                  value: 'Metric (°C)',
                  onTap: () {},
                ),
              ),
            ),
            GoldenTestScenario(
              name: 'informational',
              child: frame(
                theme,
                const SettingsTile(
                  icon: Icons.info_outline_rounded,
                  label: 'Version',
                  value: '1.0.0 (1)',
                ),
              ),
            ),
            GoldenTestScenario(
              name: 'destructive',
              child: frame(
                theme,
                SettingsTile(
                  icon: Icons.bolt_rounded,
                  label: 'Force crash',
                  showChevron: false,
                  isDestructive: true,
                  onTap: () {},
                ),
              ),
            ),
            GoldenTestScenario(
              name: 'no value + chevron',
              child: frame(
                theme,
                SettingsTile(
                  icon: Icons.bug_report_outlined,
                  label: 'Logs',
                  onTap: () {},
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
