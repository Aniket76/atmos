import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:weather_app/app/theme/app_theme.dart';
import 'package:weather_app/app/theme/extensions/app_colors.dart';
import 'package:weather_app/app/theme/extensions/aqi_colors.dart';
import 'package:weather_app/app/theme/extensions/condition_colors.dart';
import 'package:weather_app/app/theme/extensions/condition_tint.dart';

/// WCAG 2.x contrast ratio between two opaque colours.
double contrast(Color a, Color b) {
  final la = a.computeLuminance();
  final lb = b.computeLuminance();
  return (math.max(la, lb) + 0.05) / (math.min(la, lb) + 0.05);
}

/// Guards the contrast promises in DESIGN.md §3 and §7, so a token change
/// that breaks accessibility fails CI instead of shipping.
void main() {
  for (final (name, theme) in [
    ('light', AppTheme.light()),
    ('dark', AppTheme.dark()),
  ]) {
    final scheme = theme.colorScheme;
    final colors = theme.extension<AppColors>()!;
    final conditions = theme.extension<ConditionColors>()!;
    final aqi = theme.extension<AqiColors>()!;

    void expectRatio(Color fg, Color bg, double min, String what) {
      expect(
        contrast(fg, bg),
        greaterThanOrEqualTo(min),
        reason: '$name: $what',
      );
    }

    group('$name theme contrast', () {
      test('ink, ink-muted and ink-faint are ≥ 4.5:1 on every surface', () {
        final backgrounds = {
          'bg': scheme.surface,
          'surface': scheme.surfaceContainerLowest,
          'surface-2': scheme.surfaceContainer,
        };
        final inks = {
          'ink': scheme.onSurface,
          'ink-muted': scheme.onSurfaceVariant,
          'ink-faint': colors.inkFaint,
        };
        for (final bg in backgrounds.entries) {
          for (final ink in inks.entries) {
            expectRatio(ink.value, bg.value, 4.5, '${ink.key} on ${bg.key}');
          }
        }
      });

      test('the focus ring (primary) is ≥ 3:1 on bg and surface', () {
        expectRatio(scheme.primary, scheme.surface, 3, 'focus ring on bg');
        expectRatio(
          scheme.primary,
          scheme.surfaceContainerLowest,
          3,
          'focus ring on surface',
        );
      });

      test('control outlines (border-strong) are ≥ 3:1 on bg', () {
        expectRatio(scheme.outline, scheme.surface, 3, 'border-strong on bg');
      });

      test('on-colours are ≥ 4.5:1 on their containers', () {
        expectRatio(scheme.onPrimary, scheme.primary, 4.5, 'on-primary');
        expectRatio(
          scheme.onPrimaryContainer,
          scheme.primaryContainer,
          4.5,
          'on-primary-container',
        );
        expectRatio(scheme.onError, scheme.error, 4.5, 'on-danger');
        expectRatio(colors.onOffline, colors.offline, 4.5, 'on-offline');
        expectRatio(colors.onDevRibbon, colors.devRibbon, 4.5, 'dev ribbon');
        expectRatio(
          scheme.onInverseSurface,
          scheme.inverseSurface,
          4.5,
          'snackbar text',
        );
        expectRatio(
          scheme.inversePrimary,
          scheme.inverseSurface,
          4.5,
          'snackbar action',
        );
      });

      test('signal text colours are ≥ 4.5:1 on bg and surface', () {
        final signals = {
          'primary': scheme.primary,
          'danger': scheme.error,
          'warning': colors.warning,
          'success': colors.success,
        };
        for (final signal in signals.entries) {
          expectRatio(signal.value, scheme.surface, 4.5, '${signal.key} on bg');
          expectRatio(
            signal.value,
            scheme.surfaceContainerLowest,
            4.5,
            '${signal.key} on surface',
          );
        }
      });

      // Rain-chance captions sit in cards (hourly strip, daily list, day
      // detail), on the screen background and on the current hourly tile.
      test('rain text is ≥ 4.5:1 on every background it appears on', () {
        final backgrounds = {
          'bg': scheme.surface,
          'surface': scheme.surfaceContainerLowest,
          'primary-container': scheme.primaryContainer,
        };
        for (final background in backgrounds.entries) {
          expectRatio(
            colors.rain,
            background.value,
            4.5,
            'rain on ${background.key}',
          );
        }
      });

      test('condition on-container is ≥ 10:1 and its muted form ≥ 4.5:1', () {
        for (final key in ConditionTintKey.values) {
          final tint = conditions.of(key);
          expectRatio(tint.onContainer, tint.container, 10, '$key on');
          final muted = Color.alphaBlend(tint.onContainerMuted, tint.container);
          expectRatio(muted, tint.container, 4.5, '$key muted');
        }
      });

      test('AQI labels are ≥ 4.5:1 on their swatches', () {
        for (var index = 1; index <= 5; index++) {
          expectRatio(
            aqi.foregroundFor(index),
            aqi.backgroundFor(index),
            4.5,
            'AQI $index',
          );
        }
      });
    });
  }
}
