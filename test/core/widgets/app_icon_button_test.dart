import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:weather_app/app/theme/app_theme.dart';
import 'package:weather_app/core/widgets/app_icon_button.dart';

import '../../helpers/pump_app.dart';

void main() {
  group('AppIconButton', () {
    Widget subject({bool tonal = false, VoidCallback? onPressed}) {
      return Center(
        child: AppIconButton(
          icon: Icons.search_rounded,
          tooltip: 'Search',
          tonal: tonal,
          onPressed: onPressed ?? () {},
        ),
      );
    }

    testWidgets('draws the icon at 24 dp in a 48 × 48 button', (tester) async {
      await tester.pumpApp(subject());

      expect(find.byIcon(Icons.search_rounded), findsOneWidget);
      expect(tester.getSize(find.byIcon(Icons.search_rounded)).width, 24);
      expect(tester.getSize(find.byType(IconButton)), const Size.square(48));
    });

    testWidgets('uses the tooltip as its semantics label', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpApp(subject());

      expect(find.byTooltip('Search'), findsOneWidget);
      expect(
        tester.getSemantics(find.byType(IconButton)),
        matchesSemantics(
          label: 'Search',
          isButton: true,
          hasEnabledState: true,
          isEnabled: true,
          isFocusable: true,
          hasTapAction: true,
          hasFocusAction: true,
        ),
      );
      await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
      await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
      handle.dispose();
    });

    testWidgets('calls onPressed when tapped', (tester) async {
      var taps = 0;
      await tester.pumpApp(subject(onPressed: () => taps++));

      await tester.tap(find.byType(AppIconButton));
      expect(taps, 1);
    });

    for (final (name, theme) in [
      ('light', AppTheme.light()),
      ('dark', AppTheme.dark()),
    ]) {
      testWidgets('tonal draws the surface-2 circle ($name)', (tester) async {
        await tester.pumpApp(subject(tonal: true), theme: theme);

        final style = tester.widget<IconButton>(find.byType(IconButton)).style;
        expect(
          style?.backgroundColor?.resolve({}),
          theme.colorScheme.surfaceContainer,
        );
        expect(
          style?.foregroundColor?.resolve({}),
          theme.colorScheme.onSurface,
        );
      });
    }

    testWidgets('uses onSurface by default', (tester) async {
      await tester.pumpApp(subject());

      final style = tester.widget<IconButton>(find.byType(IconButton)).style;
      expect(
        style?.foregroundColor?.resolve({}),
        AppTheme.light().colorScheme.onSurface,
      );
    });

    testWidgets('uses the given colour', (tester) async {
      await tester.pumpApp(
        const Center(
          child: AppIconButton(
            icon: Icons.star_rounded,
            tooltip: 'Star',
            color: Color(0xFFFF0000),
            onPressed: null,
          ),
        ),
      );

      final style = tester.widget<IconButton>(find.byType(IconButton)).style;
      expect(style?.foregroundColor?.resolve({}), const Color(0xFFFF0000));
    });

    testWidgets('plain has no background', (tester) async {
      await tester.pumpApp(subject());

      final style = tester.widget<IconButton>(find.byType(IconButton)).style;
      expect(style?.backgroundColor?.resolve({}), isNull);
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
      await tester.pumpApp(subject());
      final scheme = Theme.of(tester.element(find.byType(IconButton)))
          .colorScheme;

      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pump();

      final material = tester.widget<Material>(
        find.descendant(
          of: find.byType(IconButton),
          matching: find.byType(Material),
        ),
      );
      final side = (material.shape! as OutlinedBorder).side;
      expect(side.color, scheme.primary);
      expect(side.width, 2);
    });
  });
}
