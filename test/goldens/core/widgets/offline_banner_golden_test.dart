import 'dart:async';

import 'package:alchemist/alchemist.dart';
import 'package:flutter/material.dart';
import 'package:weather_app/app/theme/app_theme.dart';
import 'package:weather_app/core/widgets/offline_banner.dart';

import '../../../helpers/golden_frame.dart';

// goldenTest only registers a test; its Future completes once that's done.
// main stays synchronous because the very_good test bundle calls it inside
// a synchronous group.
void main() {
  // Only the top of the screen matters: the strip, and the page under it.
  const stripHeight = 96.0;
  const page = Scaffold(body: Column(children: [OfflineBanner(visible: true)]));

  for (final (name, theme) in [
    ('light', AppTheme.light()),
    ('dark', AppTheme.dark()),
  ]) {
    unawaited(
      goldenTest(
        'OfflineBanner ($name)',
        fileName: 'offline_banner_$name',
        builder: () => GoldenTestGroup(
          children: [
            GoldenTestScenario(
              name: 'phone',
              child: GoldenFrame(
                theme: theme,
                size: Size(GoldenDevice.phone.width, stripHeight),
                child: page,
              ),
            ),
            GoldenTestScenario(
              name: 'tablet',
              child: GoldenFrame(
                theme: theme,
                size: Size(GoldenDevice.tablet.width, stripHeight),
                child: page,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
