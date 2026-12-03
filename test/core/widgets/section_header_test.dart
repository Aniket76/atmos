import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:weather_app/app/theme/app_theme.dart';
import 'package:weather_app/core/widgets/section_header.dart';

import '../../helpers/pump_app.dart';

void main() {
  group('SectionHeader', () {
    testWidgets('draws the title as an uppercase overline in English', (
      tester,
    ) async {
      await tester.pumpApp(const SectionHeader(title: 'Recent searches'));

      final text = tester.widget<Text>(find.text('RECENT SEARCHES'));
      final theme = AppTheme.light();
      expect(text.style?.fontSize, theme.textTheme.labelSmall?.fontSize);
      expect(text.style?.fontWeight, theme.textTheme.labelSmall?.fontWeight);
      expect(text.style?.color, theme.colorScheme.onSurfaceVariant);
    });

    testWidgets('keeps the title as written in other languages', (
      tester,
    ) async {
      await tester.pumpApp(
        const SectionHeader(title: 'हाल की खोजें · AQI'),
        locale: const Locale('hi'),
      );

      expect(find.text('हाल की खोजें · AQI'), findsOneWidget);
    });

    testWidgets('is a header that reads the sentence-case title', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await tester.pumpApp(const SectionHeader(title: 'Recent searches'));

      expect(find.bySemanticsLabel('Recent searches'), findsOneWidget);
      expect(
        tester.getSemantics(find.bySemanticsLabel('Recent searches')),
        matchesSemantics(label: 'Recent searches', isHeader: true),
      );
      expect(find.bySemanticsLabel('RECENT SEARCHES'), findsNothing);
      handle.dispose();
    });

    testWidgets('pads 0 top, 4 sides, 8 bottom', (tester) async {
      await tester.pumpApp(const SectionHeader(title: 'Details'));

      final padding = tester.widget<Padding>(
        find
            .descendant(
              of: find.byType(SectionHeader),
              matching: find.byType(Padding),
            )
            .first,
      );
      expect(padding.padding, const EdgeInsets.fromLTRB(4, 0, 4, 8));
    });

    testWidgets('has no action unless given', (tester) async {
      await tester.pumpApp(const SectionHeader(title: 'Details'));

      expect(find.byType(TextButton), findsNothing);
    });

    testWidgets('shows a trailing text action and calls it', (tester) async {
      var taps = 0;
      await tester.pumpApp(
        SectionHeader(
          title: 'Recent searches',
          actionLabel: 'Clear all',
          onAction: () => taps++,
        ),
      );

      await tester.tap(find.widgetWithText(TextButton, 'Clear all'));
      expect(taps, 1);
      await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
    });

    testWidgets('does not overflow with an action at text scale 2.0 on 320 '
        'wide', (tester) async {
      tester.view
        ..physicalSize = const Size(320, 568)
        ..devicePixelRatio = 1;
      addTearDown(tester.view.reset);

      await tester.pumpApp(
        SectionHeader(
          title: 'Recent searches',
          actionLabel: 'Clear all',
          onAction: () {},
        ),
        textScale: 2,
      );

      expect(tester.takeException(), isNull);
    });

    testWidgets('puts the action at the trailing edge', (tester) async {
      await tester.pumpApp(
        SectionHeader(
          title: 'Recent searches',
          actionLabel: 'Clear all',
          onAction: () {},
        ),
      );

      final header = tester.getRect(find.byType(SectionHeader));
      final button = tester.getRect(find.byType(TextButton));
      expect(header.right - button.right, lessThanOrEqualTo(8));
    });

    test('asserts that the action label and callback go together', () {
      expect(
        () => SectionHeader(title: 'Details', actionLabel: 'Clear all'),
        throwsAssertionError,
      );
      expect(
        () => SectionHeader(title: 'Details', onAction: () {}),
        throwsAssertionError,
      );
    });
  });
}
