import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:weather_app/core/widgets/app_button.dart';

import '../../helpers/pump_app.dart';

void main() {
  group('AppButton', () {
    testWidgets('primary is a FilledButton 52 high', (tester) async {
      await tester.pumpApp(
        Center(
          child: AppButton.primary(label: 'Retry', onPressed: () {}),
        ),
      );

      expect(find.byType(FilledButton), findsOneWidget);
      expect(find.text('Retry'), findsOneWidget);
      expect(tester.getSize(find.byType(FilledButton)).height, 52);
    });

    testWidgets('secondary is an OutlinedButton 52 high', (tester) async {
      await tester.pumpApp(
        Center(
          child: AppButton.secondary(label: 'Search', onPressed: () {}),
        ),
      );

      expect(find.byType(OutlinedButton), findsOneWidget);
      expect(tester.getSize(find.byType(OutlinedButton)).height, 52);
    });

    testWidgets('text is a TextButton with a 48 dp target', (tester) async {
      await tester.pumpApp(
        Center(
          child: AppButton.text(label: 'Clear all', onPressed: () {}),
        ),
      );

      expect(find.byType(TextButton), findsOneWidget);
      final size = tester.getSize(find.byType(TextButton));
      expect(size.height, 48);
      expect(size.width, greaterThanOrEqualTo(48));
    });

    testWidgets('calls onPressed when tapped', (tester) async {
      var taps = 0;
      await tester.pumpApp(
        Center(
          child: AppButton.primary(label: 'Go', onPressed: () => taps++),
        ),
      );

      await tester.tap(find.byType(AppButton));
      expect(taps, 1);
    });

    testWidgets('is disabled when onPressed is null', (tester) async {
      await tester.pumpApp(
        const Center(child: AppButton.primary(label: 'Go', onPressed: null)),
      );

      final button = tester.widget<FilledButton>(find.byType(FilledButton));
      expect(button.enabled, isFalse);
    });

    testWidgets('draws the leading icon at 20 dp', (tester) async {
      await tester.pumpApp(
        Center(
          child: AppButton.primary(
            label: 'Use my location',
            icon: Icons.my_location_rounded,
            onPressed: () {},
          ),
        ),
      );

      final icon = tester.widget<Icon>(find.byIcon(Icons.my_location_rounded));
      expect(icon.size, AppButton.iconSize);
    });

    testWidgets('expanded fills the available width', (tester) async {
      await tester.pumpApp(
        Center(
          child: SizedBox(
            width: 300,
            child: Column(
              children: [
                AppButton.primary(
                  label: 'Go',
                  expanded: true,
                  onPressed: () {},
                ),
              ],
            ),
          ),
        ),
      );

      expect(tester.getSize(find.byType(FilledButton)).width, 300);
    });

    group('isLoading', () {
      Widget button({required bool isLoading, VoidCallback? onPressed}) {
        return Center(
          child: AppButton.primary(
            label: 'Use my location',
            isLoading: isLoading,
            onPressed: onPressed ?? () {},
          ),
        );
      }

      testWidgets('shows a 20 dp progress indicator and keeps the width', (
        tester,
      ) async {
        await tester.pumpApp(button(isLoading: false));
        final idleWidth = tester.getSize(find.byType(FilledButton)).width;

        await tester.pumpApp(button(isLoading: true));

        expect(find.byType(CircularProgressIndicator), findsOneWidget);
        expect(
          tester.getSize(find.byType(CircularProgressIndicator)),
          const Size.square(AppButton.iconSize),
        );
        expect(tester.getSize(find.byType(FilledButton)).width, idleWidth);
      });

      testWidgets('ignores taps but keeps the enabled look', (tester) async {
        var taps = 0;
        await tester.pumpApp(button(isLoading: true, onPressed: () => taps++));

        await tester.tap(find.byType(AppButton));

        expect(taps, 0);
        final filled = tester.widget<FilledButton>(find.byType(FilledButton));
        expect(filled.enabled, isTrue);
      });

      testWidgets('keeps the label for screen readers and says loading', (
        tester,
      ) async {
        final handle = tester.ensureSemantics();
        await tester.pumpApp(button(isLoading: true));

        expect(
          tester.getSemantics(find.byType(FilledButton)),
          matchesSemantics(
            isButton: true,
            hasEnabledState: true,
            isEnabled: true,
            isFocusable: true,
            hasTapAction: true,
            hasFocusAction: true,
            label: 'Use my location\nLoading',
          ),
        );
        handle.dispose();
      });

      testWidgets('uses the button foreground for the indicator', (
        tester,
      ) async {
        await tester.pumpApp(button(isLoading: true));

        final indicator = tester.widget<CircularProgressIndicator>(
          find.byType(CircularProgressIndicator),
        );
        final scheme = Theme.of(tester.element(find.byType(FilledButton)))
            .colorScheme;
        expect(indicator.color, scheme.onPrimary);
      });
    });

    testWidgets('meets the tap target and labelling guidelines', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await tester.pumpApp(
        Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              AppButton.primary(label: 'Primary', onPressed: () {}),
              AppButton.secondary(label: 'Secondary', onPressed: () {}),
              AppButton.text(label: 'Text', onPressed: () {}),
            ],
          ),
        ),
      );

      await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
      await expectLater(tester, meetsGuideline(iOSTapTargetGuideline));
      await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
      await expectLater(tester, meetsGuideline(textContrastGuideline));
      handle.dispose();
    });

    testWidgets('does not overflow at 2.0× text scale', (tester) async {
      await tester.pumpApp(
        Center(
          child: SizedBox(
            width: 240,
            child: AppButton.primary(
              label: 'Search a city instead',
              icon: Icons.search_rounded,
              expanded: true,
              onPressed: () {},
            ),
          ),
        ),
        textScale: 2,
      );

      expect(tester.takeException(), isNull);
    });

    testWidgets('paints the focus ring when focused with the keyboard', (
      tester,
    ) async {
      FocusManager.instance.highlightStrategy =
          FocusHighlightStrategy.alwaysTraditional;
      addTearDown(
        () => FocusManager.instance.highlightStrategy =
            FocusHighlightStrategy.automatic,
      );
      await tester.pumpApp(
        Center(
          child: AppButton.primary(label: 'Retry', onPressed: () {}),
        ),
      );
      final scheme = Theme.of(tester.element(find.text('Retry'))).colorScheme;

      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pump();

      final material = tester.widget<Material>(
        find.descendant(
          of: find.byType(FilledButton),
          matching: find.byType(Material),
        ),
      );
      final shape = material.shape! as StadiumBorder;
      expect(shape.side.color, scheme.primary);
      expect(shape.side.width, 2);
    });
  });
}
