import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:weather_app/app/theme/app_theme.dart';
import 'package:weather_app/features/settings/presentation/widgets/settings_tile.dart';

import '../../../../helpers/pump_app.dart';

void main() {
  Future<void> pumpTile(
    WidgetTester tester, {
    String label = 'Units',
    String? value = 'Metric (°C)',
    VoidCallback? onTap,
    bool showChevron = true,
    bool isDestructive = false,
    double textScale = 1,
    ThemeData? theme,
    Size? size,
  }) {
    if (size != null) {
      tester.view
        ..physicalSize = size
        ..devicePixelRatio = 1;
      addTearDown(tester.view.reset);
    }
    return tester.pumpApp(
      Card(
        child: SettingsTile(
          icon: Icons.thermostat_rounded,
          label: label,
          value: value,
          onTap: onTap,
          showChevron: showChevron,
          isDestructive: isDestructive,
        ),
      ),
      textScale: textScale,
      theme: theme,
    );
  }

  group('SettingsTile', () {
    testWidgets('shows the label, the value and a chevron', (tester) async {
      await pumpTile(tester, onTap: () {});

      expect(find.text('Units'), findsOneWidget);
      expect(find.text('Metric (°C)'), findsOneWidget);
      expect(find.byIcon(Icons.chevron_right_rounded), findsOneWidget);
    });

    testWidgets('hides the chevron when showChevron is false', (tester) async {
      await pumpTile(tester, onTap: () {}, showChevron: false);

      expect(find.byIcon(Icons.chevron_right_rounded), findsNothing);
    });

    testWidgets('is informational with no onTap: no chevron, not a button', (
      tester,
    ) async {
      await pumpTile(tester);

      expect(find.byIcon(Icons.chevron_right_rounded), findsNothing);
      expect(tester.widget<ListTile>(find.byType(ListTile)).onTap, isNull);
      expect(
        tester.getSemantics(find.byType(SettingsTile)),
        isNot(matchesSemantics(isButton: true)),
      );
    });

    testWidgets('calls onTap when tapped', (tester) async {
      var taps = 0;
      await pumpTile(tester, onTap: () => taps++);

      await tester.tap(find.byType(SettingsTile));

      expect(taps, 1);
    });

    testWidgets('reads "Units, Metric (°C)" as one button node', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await pumpTile(tester, onTap: () {});

      expect(
        tester.getSemantics(find.byType(SettingsTile)),
        matchesSemantics(
          label: 'Units, Metric (°C)',
          isButton: true,
          hasTapAction: true,
        ),
      );
      handle.dispose();
    });

    testWidgets('reads only the label when there is no value', (tester) async {
      final handle = tester.ensureSemantics();
      await pumpTile(tester, label: 'Logs', value: null, onTap: () {});

      expect(
        tester.getSemantics(find.byType(SettingsTile)),
        matchesSemantics(label: 'Logs', isButton: true, hasTapAction: true),
      );
      handle.dispose();
    });

    testWidgets('draws a destructive label and icon in colorScheme.error', (
      tester,
    ) async {
      await pumpTile(
        tester,
        label: 'Force crash',
        value: null,
        onTap: () {},
        isDestructive: true,
      );

      final error = Theme.of(tester.element(find.byType(ListTile)))
          .colorScheme
          .error;
      expect(tester.widget<Text>(find.text('Force crash')).style?.color, error);
      expect(
        tester.widget<Icon>(find.byIcon(Icons.thermostat_rounded)).color,
        error,
      );
    });

    testWidgets('fills the well with surface-2', (tester) async {
      await pumpTile(tester);

      final scheme = Theme.of(tester.element(find.byType(ListTile)))
          .colorScheme;
      final well = tester.widget<DecoratedBox>(
        find
            .ancestor(
              of: find.byIcon(Icons.thermostat_rounded),
              matching: find.byType(DecoratedBox),
            )
            .first,
      );
      expect((well.decoration as BoxDecoration).color, scheme.surfaceContainer);
    });

    testWidgets('ellipsizes a long value on one line at 1.0', (tester) async {
      await pumpTile(
        tester,
        value: 'A very long home city name that cannot possibly fit here',
        size: const Size(320, 568),
      );

      final text = tester.widget<Text>(
        find.textContaining('A very long home city'),
      );
      expect(text.maxLines, 1);
      expect(text.overflow, TextOverflow.ellipsis);
      expect(tester.takeException(), isNull);
    });

    testWidgets('moves the value under the label from text scale 1.6', (
      tester,
    ) async {
      await pumpTile(tester, textScale: 1.6);

      final label = tester.getBottomLeft(find.text('Units'));
      final value = tester.getTopLeft(find.text('Metric (°C)'));
      expect(value.dy, greaterThanOrEqualTo(label.dy - 1));
      expect(find.text('Metric (°C)'), findsOneWidget);
    });

    testWidgets('keeps the value beside the label below text scale 1.6', (
      tester,
    ) async {
      await pumpTile(tester, textScale: 1.3);

      final label = tester.getCenter(find.text('Units'));
      final value = tester.getCenter(find.text('Metric (°C)'));
      expect((value.dy - label.dy).abs(), lessThan(4));
    });

    testWidgets('does not overflow at text scale 2.0 on 320 wide', (
      tester,
    ) async {
      await pumpTile(
        tester,
        label: 'Open-source licences and more',
        value: 'A long value that has to wrap',
        onTap: () {},
        textScale: 2,
        size: const Size(320, 568),
      );

      expect(tester.takeException(), isNull);
    });

    testWidgets('renders in the dark theme', (tester) async {
      await pumpTile(tester, onTap: () {}, theme: AppTheme.dark());

      expect(find.text('Units'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  });
}
