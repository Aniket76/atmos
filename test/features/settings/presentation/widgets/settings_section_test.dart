import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:weather_app/app/theme/extensions/context_theme_x.dart';
import 'package:weather_app/core/widgets/section_header.dart';
import 'package:weather_app/features/settings/presentation/widgets/settings_section.dart';
import 'package:weather_app/features/settings/presentation/widgets/settings_tile.dart';

import '../../../../helpers/pump_app.dart';

void main() {
  const tiles = [
    SettingsTile(icon: Icons.thermostat_rounded, label: 'Units'),
    SettingsTile(icon: Icons.contrast_rounded, label: 'Theme'),
    SettingsTile(icon: Icons.translate_rounded, label: 'Language'),
  ];

  Future<void> pumpSection(
    WidgetTester tester, {
    String title = 'Preferences',
    List<Widget> children = tiles,
    String? badge,
    Locale locale = const Locale('en'),
    double textScale = 1,
    Size? size,
  }) {
    if (size != null) {
      tester.view
        ..physicalSize = size
        ..devicePixelRatio = 1;
      addTearDown(tester.view.reset);
    }
    return tester.pumpApp(
      SingleChildScrollView(
        child: SettingsSection(title: title, badge: badge, children: children),
      ),
      locale: locale,
      textScale: textScale,
    );
  }

  group('SettingsSection', () {
    testWidgets('shows the header and the tiles in a card', (tester) async {
      await pumpSection(tester);

      expect(find.byType(SectionHeader), findsOneWidget);
      expect(find.text('PREFERENCES'), findsOneWidget);
      expect(
        find.descendant(
          of: find.byType(Card),
          matching: find.byType(SettingsTile),
        ),
        findsNWidgets(3),
      );
    });

    testWidgets('puts an inset-56 divider between tiles and none after the '
        'last', (tester) async {
      await pumpSection(tester);

      final dividers = tester.widgetList<Divider>(find.byType(Divider));
      expect(dividers, hasLength(2));
      expect(dividers.every((d) => d.indent == 56), isTrue);
    });

    testWidgets('shows no divider for a single tile', (tester) async {
      await pumpSection(tester, children: [tiles.first]);

      expect(find.byType(Divider), findsNothing);
    });

    testWidgets('draws the badge in dev-ribbon with on-dev-ribbon text', (
      tester,
    ) async {
      await pumpSection(tester, title: 'Developer', badge: 'DEV');

      final context = tester.element(find.byType(SettingsSection));
      final text = tester.widget<Text>(find.text('DEV'));
      expect(text.style?.color, context.colors.onDevRibbon);
      final chip = tester.widget<DecoratedBox>(
        find
            .ancestor(of: find.text('DEV'), matching: find.byType(DecoratedBox))
            .first,
      );
      expect(
        (chip.decoration as BoxDecoration).color,
        context.colors.devRibbon,
      );
    });

    testWidgets('reads "Developer, DEV" as one header node', (tester) async {
      final handle = tester.ensureSemantics();
      await pumpSection(tester, title: 'Developer', badge: 'DEV');

      expect(
        tester.getSemantics(find.bySemanticsLabel('Developer, DEV')),
        matchesSemantics(label: 'Developer, DEV', isHeader: true),
      );
      handle.dispose();
    });

    testWidgets('keeps the plain SectionHeader semantics without a badge', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await pumpSection(tester);

      expect(
        tester.getSemantics(find.bySemanticsLabel('Preferences').first),
        matchesSemantics(label: 'Preferences', isHeader: true),
      );
      handle.dispose();
    });

    testWidgets('does not overflow at text scale 2.0 on 320 wide', (
      tester,
    ) async {
      await pumpSection(
        tester,
        title: 'Developer',
        badge: 'DEV',
        textScale: 2,
        size: const Size(320, 568),
      );

      expect(tester.takeException(), isNull);
    });

    testWidgets('renders in Hindi with no upper-casing', (tester) async {
      await pumpSection(
        tester,
        title: 'प्राथमिकताएँ',
        locale: const Locale('hi'),
      );

      expect(find.text('प्राथमिकताएँ'), findsOneWidget);
    });
  });
}
