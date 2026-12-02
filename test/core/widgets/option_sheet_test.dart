import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:weather_app/app/theme/app_theme.dart';
import 'package:weather_app/app/theme/tokens/app_durations.dart';
import 'package:weather_app/core/widgets/option_sheet.dart';
import 'package:weather_app/core/widgets/option_sheet_item.dart';

import '../../helpers/pump_app.dart';

enum _Theme { system, light, dark }

void main() {
  group('OptionSheet', () {
    const options = [
      OptionSheetItem(value: _Theme.system, label: 'System default'),
      OptionSheetItem(value: _Theme.light, label: 'Light'),
      OptionSheetItem(
        value: _Theme.dark,
        label: 'Dark',
        subtitle: 'Easier on the eyes at night',
      ),
    ];

    late BuildContext context;

    // The sheet's result, set by [open]. Not returned from [open]: an async
    // function would wait for it, and nothing picks until the test taps.
    late Future<_Theme?> result;

    Future<void> open(
      WidgetTester tester, {
      _Theme? selected = _Theme.system,
      bool disableAnimations = false,
      double textScale = 1,
    }) async {
      await tester.pumpApp(
        Builder(
          builder: (c) {
            context = c;
            return const SizedBox.shrink();
          },
        ),
        disableAnimations: disableAnimations,
        textScale: textScale,
      );
      result = showOptionSheet<_Theme>(
        context,
        title: 'Theme',
        options: options,
        selected: selected,
      );
      await tester.pumpAndSettle();
    }

    bool isSelected(WidgetTester tester, String label) {
      final tile = tester.widget<RadioListTile<_Theme>>(
        find.widgetWithText(RadioListTile<_Theme>, label),
      );
      final group = tester.widget<RadioGroup<_Theme>>(
        find.byType(RadioGroup<_Theme>),
      );
      return tile.value == group.groupValue;
    }

    testWidgets('shows the title as a header and one radio row per option', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await open(tester);

      expect(find.byType(BottomSheet), findsOneWidget);
      expect(
        tester.getSemantics(find.text('Theme')),
        matchesSemantics(label: 'Theme', isHeader: true),
      );
      expect(
        tester.widget<Text>(find.text('Theme')).style?.fontSize,
        AppTheme.light().textTheme.titleLarge?.fontSize,
      );
      expect(find.byType(RadioListTile<_Theme>), findsNWidgets(3));
      for (final label in ['System default', 'Light', 'Dark']) {
        expect(
          tester
              .getSize(find.widgetWithText(RadioListTile<_Theme>, label))
              .height,
          greaterThanOrEqualTo(56),
        );
      }
      handle.dispose();
    });

    testWidgets('shows the subtitle as a muted caption', (tester) async {
      await open(tester);

      final subtitle = tester.widget<Text>(
        find.text('Easier on the eyes at night'),
      );
      final theme = AppTheme.light();
      expect(subtitle.style?.fontSize, theme.textTheme.bodySmall?.fontSize);
      expect(subtitle.style?.color, theme.colorScheme.onSurfaceVariant);
    });

    testWidgets('marks the current value as selected', (tester) async {
      await open(tester, selected: _Theme.light);

      expect(isSelected(tester, 'Light'), isTrue);
      expect(isSelected(tester, 'System default'), isFalse);
    });

    testWidgets('selects nothing when the current value is null', (
      tester,
    ) async {
      await open(tester, selected: null);

      expect(
        tester
            .widget<RadioGroup<_Theme>>(find.byType(RadioGroup<_Theme>))
            .groupValue,
        isNull,
      );
    });

    testWidgets('selects the tapped row, then closes with it after '
        'motion-fast', (tester) async {
      await open(tester);

      final route = ModalRoute.of(
        tester.element(find.byType(OptionSheet<_Theme>)),
      )!;

      await tester.tap(find.text('Dark'));
      await tester.pump();
      expect(isSelected(tester, 'Dark'), isTrue);
      await tester.pump(const Duration(milliseconds: 1));
      expect(route.isActive, isTrue);

      await tester.pump(AppDurations.fast);
      await tester.pumpAndSettle();
      expect(find.byType(BottomSheet), findsNothing);
      expect(await result, _Theme.dark);
    });

    testWidgets('ignores a second tap while closing', (tester) async {
      await open(tester);

      await tester.tap(find.text('Dark'));
      await tester.pump();
      await tester.tap(find.text('Light'));
      await tester.pumpAndSettle();

      expect(await result, _Theme.dark);
    });

    testWidgets('closes without waiting when animations are disabled', (
      tester,
    ) async {
      await open(tester, disableAnimations: true);
      final route = ModalRoute.of(
        tester.element(find.byType(OptionSheet<_Theme>)),
      )!;

      await tester.tap(find.text('Light'));
      await tester.pump();
      // A zero delay still needs fake time to move to fire.
      await tester.pump(const Duration(milliseconds: 1));
      expect(route.isActive, isFalse);

      await tester.pumpAndSettle();
      expect(await result, _Theme.light);
    });

    testWidgets('completes with null when dismissed without a pick', (
      tester,
    ) async {
      await open(tester);

      await tester.tapAt(const Offset(10, 10));
      await tester.pumpAndSettle();

      expect(find.byType(BottomSheet), findsNothing);
      expect(await result, isNull);
    });

    testWidgets('fits at 2.0× text scale', (tester) async {
      await open(tester, textScale: 2);

      expect(tester.takeException(), isNull);
      expect(find.text('Dark'), findsOneWidget);
    });

    testWidgets('meets the tap target guideline', (tester) async {
      final handle = tester.ensureSemantics();
      await open(tester);

      await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
      await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
      handle.dispose();
    });
  });
}
