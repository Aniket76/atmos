import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:weather_app/app/theme/tokens/app_durations.dart';

void main() {
  group('AppDurations', () {
    test('match the motion tokens', () {
      expect(AppDurations.fast, const Duration(milliseconds: 120));
      expect(AppDurations.base, const Duration(milliseconds: 220));
      expect(AppDurations.slow, const Duration(milliseconds: 360));
      expect(AppDurations.fastCurve, Curves.easeOut);
      expect(AppDurations.baseCurve, Curves.easeOutCubic);
      expect(AppDurations.slowCurve, Curves.easeInOutCubic);
    });

    test('match the snackbar display times', () {
      expect(AppDurations.snackBar, const Duration(seconds: 4));
      expect(AppDurations.snackBarWithAction, const Duration(seconds: 6));
    });

    group('resolveFor', () {
      test('returns the duration', () {
        expect(
          AppDurations.resolveFor(AppDurations.base, disableAnimations: false),
          AppDurations.base,
        );
      });

      test('returns zero when animations are disabled', () {
        expect(
          AppDurations.resolveFor(AppDurations.base, disableAnimations: true),
          Duration.zero,
        );
      });
    });

    group('resolve', () {
      Future<Duration> resolveWith(
        WidgetTester tester, {
        required bool disableAnimations,
      }) async {
        late Duration resolved;
        await tester.pumpWidget(
          MediaQuery(
            data: MediaQueryData(disableAnimations: disableAnimations),
            child: Builder(
              builder: (context) {
                resolved = AppDurations.resolve(context, AppDurations.base);
                return const SizedBox.shrink();
              },
            ),
          ),
        );
        return resolved;
      }

      testWidgets('returns the duration when animations are on', (
        tester,
      ) async {
        expect(
          await resolveWith(tester, disableAnimations: false),
          AppDurations.base,
        );
      });

      testWidgets('returns zero when the user disables animations', (
        tester,
      ) async {
        expect(
          await resolveWith(tester, disableAnimations: true),
          Duration.zero,
        );
      });
    });
  });
}
