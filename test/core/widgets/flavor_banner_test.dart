import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:weather_app/app/theme/app_theme.dart';
import 'package:weather_app/app/theme/extensions/app_colors.dart';
import 'package:weather_app/core/config/flavor.dart';
import 'package:weather_app/core/widgets/flavor_banner.dart';

import '../../helpers/pump_app.dart';

void main() {
  group('FlavorBanner', () {
    const child = Text('app');

    testWidgets('draws the red DEV ribbon top-end in the dev flavor', (
      tester,
    ) async {
      await tester.pumpApp(
        const FlavorBanner(flavor: Flavor.dev, child: child),
      );

      final banner = tester.widget<Banner>(find.byType(Banner));
      expect(banner.message, 'DEV');
      expect(banner.location, BannerLocation.topEnd);
      expect(banner.color, AppColors.light.devRibbon);
      expect(banner.textStyle.color, AppColors.light.onDevRibbon);
      expect(
        banner.textStyle.fontFamily,
        AppTheme.light().textTheme.labelSmall?.fontFamily,
      );
      expect(find.text('app'), findsOneWidget);
    });

    testWidgets('keeps the Latin DEV label in Hindi', (tester) async {
      await tester.pumpApp(
        const FlavorBanner(flavor: Flavor.dev, child: child),
        locale: const Locale('hi'),
      );

      expect(tester.widget<Banner>(find.byType(Banner)).message, 'DEV');
    });

    testWidgets('returns the child untouched in the prod flavor', (
      tester,
    ) async {
      await tester.pumpApp(
        const FlavorBanner(flavor: Flavor.prod, child: child),
      );

      expect(find.byType(Banner), findsNothing);
      expect(find.text('app'), findsOneWidget);
    });
  });
}
