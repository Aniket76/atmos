import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:weather_app/features/search/domain/entities/recent_search.dart';
import 'package:weather_app/features/search/presentation/widgets/recent_search_tile.dart';

import '../../../../helpers/pump_app.dart';
import '../../../../helpers/search_fixtures.dart';

void main() {
  Future<void> pumpTile(
    WidgetTester tester, {
    RecentSearch? recent,
    VoidCallback? onTap,
    double textScale = 1,
  }) => tester.pumpApp(
    RecentSearchTile(
      recent: recent ?? recentSearch(london),
      onTap: onTap ?? () {},
    ),
    textScale: textScale,
  );

  testWidgets('shows the history icon at 20 in ink-muted', (tester) async {
    await pumpTile(tester);

    final icon = tester.widget<Icon>(find.byIcon(Icons.history_rounded));
    final scheme = Theme.of(tester.element(find.byType(ListTile))).colorScheme;
    expect(icon.size, RecentSearchTile.iconSize);
    expect(icon.color, scheme.onSurfaceVariant);
  });

  testWidgets('shows the city and State, Country', (tester) async {
    await pumpTile(tester);

    expect(find.text('London'), findsOneWidget);
    expect(find.text('England, GB'), findsOneWidget);
  });

  testWidgets('shows only the country without a state', (tester) async {
    await pumpTile(tester, recent: recentSearch(singapore));

    expect(find.text('SG'), findsOneWidget);
  });

  testWidgets('calls onTap', (tester) async {
    var taps = 0;
    await pumpTile(tester, onTap: () => taps++);

    await tester.tap(find.byType(ListTile));

    expect(taps, 1);
  });

  testWidgets('is at least 64 high', (tester) async {
    await pumpTile(tester);

    expect(
      tester.getSize(find.byType(ListTile)).height,
      greaterThanOrEqualTo(RecentSearchTile.minHeight),
    );
  });

  testWidgets('has no trailing icon', (tester) async {
    await pumpTile(tester);

    expect(tester.widget<ListTile>(find.byType(ListTile)).trailing, isNull);
  });

  testWidgets('does not overflow at text scale 2.0 on 320 wide', (
    tester,
  ) async {
    tester.view
      ..physicalSize = const Size(320, 640)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await pumpTile(tester, textScale: 2);

    expect(tester.takeException(), isNull);
  });
}
