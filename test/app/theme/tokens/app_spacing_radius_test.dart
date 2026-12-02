import 'package:flutter/painting.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:weather_app/app/theme/tokens/app_radius.dart';
import 'package:weather_app/app/theme/tokens/app_spacing.dart';

void main() {
  test('AppSpacing follows the 4-pt scale in DESIGN.md §3.5', () {
    expect(
      [
        AppSpacing.s1,
        AppSpacing.s2,
        AppSpacing.s3,
        AppSpacing.s4,
        AppSpacing.s5,
        AppSpacing.s6,
        AppSpacing.s8,
        AppSpacing.s10,
        AppSpacing.s12,
      ],
      [4, 8, 12, 16, 20, 24, 32, 40, 48],
    );
  });

  group('AppRadius', () {
    test('values match DESIGN.md §3.6', () {
      expect(
        [AppRadius.sm, AppRadius.md, AppRadius.lg, AppRadius.xl],
        [8, 12, 20, 28],
      );
      expect(AppRadius.full, 999);
    });

    test('border helpers round every corner by their value', () {
      expect(AppRadius.borderSm, BorderRadius.circular(8));
      expect(AppRadius.borderMd, BorderRadius.circular(12));
      expect(AppRadius.borderLg, BorderRadius.circular(20));
      expect(AppRadius.borderXl, BorderRadius.circular(28));
      expect(AppRadius.borderFull, BorderRadius.circular(999));
    });

    test('sheetTop rounds only the top corners', () {
      expect(AppRadius.sheetTop.topLeft, const Radius.circular(28));
      expect(AppRadius.sheetTop.topRight, const Radius.circular(28));
      expect(AppRadius.sheetTop.bottomLeft, Radius.zero);
      expect(AppRadius.sheetTop.bottomRight, Radius.zero);
    });
  });
}
