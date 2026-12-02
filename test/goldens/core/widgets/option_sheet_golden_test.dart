import 'dart:async';

import 'package:alchemist/alchemist.dart';
import 'package:flutter/material.dart';
import 'package:weather_app/app/theme/app_theme.dart';
import 'package:weather_app/core/widgets/option_sheet.dart';
import 'package:weather_app/core/widgets/option_sheet_item.dart';

import '../../../helpers/golden_frame.dart';

// goldenTest only registers a test; its Future completes once that's done.
// main stays synchronous because the very_good test bundle calls it inside
// a synchronous group.
void main() {
  for (final (name, theme) in [
    ('light', AppTheme.light()),
    ('dark', AppTheme.dark()),
  ]) {
    unawaited(
      goldenTest(
        'OptionSheet ($name)',
        fileName: 'option_sheet_$name',
        builder: () => GoldenTestGroup(
          columns: 2,
          children: [
            GoldenTestScenario(
              name: 'phone',
              child: GoldenFrame(
                theme: theme,
                size: GoldenDevice.phone,
                child: const _OpensThemeSheet(),
              ),
            ),
            GoldenTestScenario(
              name: 'tablet',
              child: GoldenFrame(
                theme: theme,
                size: GoldenDevice.tablet,
                child: const _OpensThemeSheet(),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// A blank page that opens the Theme sheet (the `ThemeSheet` artboard) on
/// its first frame, inside its own frame's navigator.
class _OpensThemeSheet extends StatefulWidget {
  const new();

  @override
  State<_OpensThemeSheet> createState() => _OpensThemeSheetState();
}

class _OpensThemeSheetState extends State<_OpensThemeSheet> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      unawaited(
        showOptionSheet<ThemeMode>(
          context,
          title: 'Theme',
          selected: ThemeMode.system,
          options: const [
            OptionSheetItem(value: ThemeMode.system, label: 'System default'),
            OptionSheetItem(value: ThemeMode.light, label: 'Light'),
            OptionSheetItem(
              value: ThemeMode.dark,
              label: 'Dark',
              subtitle: 'Easier on the eyes at night',
            ),
          ],
        ),
      );
    });
  }

  @override
  Widget build(BuildContext context) => const Scaffold();
}
