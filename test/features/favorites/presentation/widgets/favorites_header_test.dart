import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:weather_app/app/theme/app_theme.dart';
import 'package:weather_app/app/theme/extensions/app_colors.dart';
import 'package:weather_app/features/favorites/presentation/widgets/favorites_header.dart';

import '../../../../helpers/pump_app.dart';

void main() {
  Color counterColor(WidgetTester tester, String text) =>
      tester.widget<Text>(find.text(text)).style!.color!;

  testWidgets('shows the title as a header', (tester) async {
    await tester.pumpApp(const FavoritesHeader(count: 5, max: 10));

    expect(find.text('Favourites'), findsOneWidget);
    expect(
      tester.getSemantics(find.text('Favourites')),
      matchesSemantics(label: 'Favourites', isHeader: true),
    );
  });

  testWidgets('shows "5 of 10" in ink-muted with no icon', (tester) async {
    await tester.pumpApp(const FavoritesHeader(count: 5, max: 10));

    expect(find.text('5 of 10'), findsOneWidget);
    expect(
      counterColor(tester, '5 of 10'),
      AppTheme.light().colorScheme.onSurfaceVariant,
    );
    expect(find.byIcon(Icons.info_outline_rounded), findsNothing);
  });

  testWidgets('shows "10 of 10" in warning with the info icon', (tester) async {
    await tester.pumpApp(const FavoritesHeader(count: 10, max: 10));

    expect(
      counterColor(tester, '10 of 10'),
      AppTheme.light().extension<AppColors>()!.warning,
    );
    expect(find.byIcon(Icons.info_outline_rounded), findsOneWidget);
  });

  testWidgets('is warning above the limit ("11 of 10")', (tester) async {
    await tester.pumpApp(const FavoritesHeader(count: 11, max: 10));

    expect(
      counterColor(tester, '11 of 10'),
      AppTheme.light().extension<AppColors>()!.warning,
    );
  });

  testWidgets('reads "5 of 10 cities saved" to screen readers', (tester) async {
    await tester.pumpApp(const FavoritesHeader(count: 5, max: 10));

    expect(find.bySemanticsLabel('5 of 10 cities saved'), findsOneWidget);
  });

  testWidgets('shows no counter while loading', (tester) async {
    await tester.pumpApp(const FavoritesHeader(max: 10));

    expect(find.textContaining('of 10'), findsNothing);
  });

  testWidgets('wraps the counter under the title at text scale 2.0 on 320 '
      'wide without overflow', (tester) async {
    tester.view
      ..physicalSize = const Size(320, 568)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await tester.pumpApp(
      const FavoritesHeader(count: 10, max: 10),
      textScale: 2,
    );

    expect(tester.takeException(), isNull);
    expect(
      tester.getTopLeft(find.text('10 of 10')).dy,
      greaterThan(tester.getBottomLeft(find.text('Favourites')).dy - 1),
    );
  });

  testWidgets('shows Hindi copy', (tester) async {
    await tester.pumpApp(
      const FavoritesHeader(count: 5, max: 10),
      locale: const Locale('hi'),
    );

    expect(find.text('पसंदीदा'), findsOneWidget);
    expect(find.bySemanticsLabel('10 में से 5 शहर सहेजे गए'), findsOneWidget);
  });
}
