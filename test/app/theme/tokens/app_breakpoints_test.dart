import 'package:flutter_test/flutter_test.dart';
import 'package:weather_app/app/theme/tokens/app_breakpoints.dart';

void main() {
  group('AppBreakpoints', () {
    group('windowSizeOf', () {
      test('is compact below 600', () {
        expect(AppBreakpoints.windowSizeOf(0), WindowSizeClass.compact);
        expect(AppBreakpoints.windowSizeOf(390), WindowSizeClass.compact);
        expect(AppBreakpoints.windowSizeOf(599.9), WindowSizeClass.compact);
      });

      test('is medium from 600 up to 839', () {
        expect(AppBreakpoints.windowSizeOf(600), WindowSizeClass.medium);
        expect(AppBreakpoints.windowSizeOf(834), WindowSizeClass.medium);
        expect(AppBreakpoints.windowSizeOf(839.9), WindowSizeClass.medium);
      });

      test('is expanded from 840', () {
        expect(AppBreakpoints.windowSizeOf(840), WindowSizeClass.expanded);
        expect(AppBreakpoints.windowSizeOf(1194), WindowSizeClass.expanded);
      });
    });

    test('extends the rail from 1200', () {
      expect(AppBreakpoints.isRailExtended(1199.9), isFalse);
      expect(AppBreakpoints.isRailExtended(1200), isTrue);
    });

    test('page padding is 16 / 24 / 32 per size class', () {
      expect(AppBreakpoints.pagePadding(WindowSizeClass.compact), 16);
      expect(AppBreakpoints.pagePadding(WindowSizeClass.medium), 24);
      expect(AppBreakpoints.pagePadding(WindowSizeClass.expanded), 32);
    });

    test('content column and pane gutter match DESIGN.md §3.10', () {
      expect(AppBreakpoints.maxContentWidth, 640);
      expect(AppBreakpoints.paneGutter, 24);
    });
  });
}
