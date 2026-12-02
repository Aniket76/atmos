import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:weather_app/app/theme/app_theme.dart';
import 'package:weather_app/core/widgets/confirm_dialog.dart';

import '../../helpers/pump_app.dart';

void main() {
  group('ConfirmDialog', () {
    late BuildContext context;

    // The sheet's result, set by [open]. Not returned from [open]: an async
    // function would wait for it, and nothing picks until the test taps.
    late Future<bool> result;

    Future<void> open(
      WidgetTester tester, {
      bool isDestructive = true,
      Locale locale = const Locale('en'),
    }) async {
      await tester.pumpApp(
        Builder(
          builder: (c) {
            context = c;
            return const SizedBox.shrink();
          },
        ),
        locale: locale,
      );
      result = showConfirmDialog(
        context,
        title: 'Clear recent searches?',
        body: 'This removes all 6 recent cities.',
        confirmLabel: 'Clear',
        isDestructive: isDestructive,
      );
      await tester.pumpAndSettle();
    }

    TextButton button(WidgetTester tester, String label) =>
        tester.widget<TextButton>(find.widgetWithText(TextButton, label));

    testWidgets('shows the title, body, Cancel and the confirm label', (
      tester,
    ) async {
      await open(tester);

      expect(find.byType(AlertDialog), findsOneWidget);
      expect(find.text('Clear recent searches?'), findsOneWidget);
      expect(find.text('This removes all 6 recent cities.'), findsOneWidget);
      expect(find.widgetWithText(TextButton, 'Cancel'), findsOneWidget);
      expect(find.widgetWithText(TextButton, 'Clear'), findsOneWidget);
    });

    testWidgets('completes with true on confirm', (tester) async {
      await open(tester);

      await tester.tap(find.text('Clear'));
      await tester.pumpAndSettle();

      expect(find.byType(AlertDialog), findsNothing);
      expect(await result, isTrue);
    });

    testWidgets('completes with false on cancel', (tester) async {
      await open(tester);

      await tester.tap(find.text('Cancel'));
      await tester.pumpAndSettle();

      expect(await result, isFalse);
    });

    testWidgets('completes with false when the scrim is tapped', (
      tester,
    ) async {
      await open(tester);

      await tester.tapAt(const Offset(10, 10));
      await tester.pumpAndSettle();

      expect(find.byType(AlertDialog), findsNothing);
      expect(await result, isFalse);
    });

    testWidgets('draws a destructive confirm in danger', (tester) async {
      await open(tester);

      expect(
        button(tester, 'Clear').style?.foregroundColor?.resolve({}),
        AppTheme.lightScheme.error,
      );
    });

    testWidgets('leaves a non-destructive confirm in the theme colour', (
      tester,
    ) async {
      await open(tester, isDestructive: false);

      expect(button(tester, 'Clear').style, isNull);
    });

    testWidgets('reads Cancel from the strings', (tester) async {
      await open(tester, locale: const Locale('hi'));

      expect(find.text('रद्द करें'), findsOneWidget);
    });

    testWidgets('meets the tap target guideline', (tester) async {
      final handle = tester.ensureSemantics();
      await open(tester);

      await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
      await expectLater(tester, meetsGuideline(textContrastGuideline));
      handle.dispose();
    });
  });
}
