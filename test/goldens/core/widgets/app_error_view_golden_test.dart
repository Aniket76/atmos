import 'dart:async';

import 'package:alchemist/alchemist.dart';
import 'package:flutter/material.dart';
import 'package:weather_app/app/theme/app_theme.dart';
import 'package:weather_app/core/error/failures.dart';
import 'package:weather_app/core/widgets/app_error_view.dart';

import '../../../helpers/golden_frame.dart';

// goldenTest only registers a test; its Future completes once that's done.
// main stays synchronous because the very_good test bundle calls it inside
// a synchronous group.
void main() {
  Widget page(Failure failure) => Scaffold(
    body: AppErrorView(failure: failure, onAction: (_) {}),
  );

  for (final (name, theme) in [
    ('light', AppTheme.light()),
    ('dark', AppTheme.dark()),
  ]) {
    unawaited(
      goldenTest(
        'AppErrorView on a phone ($name)',
        fileName: 'app_error_view_phone_$name',
        builder: () => GoldenTestGroup(
          columns: 3,
          children: [
            for (final (label, failure) in [
              ('offline', const Failure.network()),
              ('401 with dev hint', const Failure.unauthorized()),
              (
                'location off, two actions',
                const Failure.locationServiceDisabled(),
              ),
            ])
              GoldenTestScenario(
                name: label,
                child: GoldenFrame(
                  theme: theme,
                  size: GoldenDevice.phone,
                  child: page(failure),
                ),
              ),
          ],
        ),
      ),
    );

    unawaited(
      goldenTest(
        'AppErrorView on a tablet ($name)',
        fileName: 'app_error_view_tablet_$name',
        builder: () => GoldenTestGroup(
          children: [
            GoldenTestScenario(
              name: 'location off, two actions',
              child: GoldenFrame(
                theme: theme,
                size: GoldenDevice.tablet,
                child: page(const Failure.locationServiceDisabled()),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
