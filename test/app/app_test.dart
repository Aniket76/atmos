import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:weather_app/app/app.dart';
import 'package:weather_app/app/theme/app_theme.dart';
import 'package:weather_app/app/theme/tokens/app_durations.dart';
import 'package:weather_app/core/config/app_config.dart';
import 'package:weather_app/core/config/flavor.dart';
import 'package:weather_app/core/l10n/l10n.dart';

void main() {
  AppConfig devConfig() => AppConfig.create(
    flavor: Flavor.dev,
    openWeatherApiKey: 'test-key',
    openWeatherBaseUrl: 'https://api.example.com',
  );

  group('App', () {
    testWidgets('renders a MaterialApp without the debug banner', (
      tester,
    ) async {
      await tester.pumpWidget(App(config: devConfig()));

      final app = tester.widget<MaterialApp>(find.byType(MaterialApp));
      expect(app.debugShowCheckedModeBanner, isFalse);
    });

    testWidgets('uses the Atmos light and dark themes, following the system', (
      tester,
    ) async {
      await tester.pumpWidget(App(config: devConfig()));

      final app = tester.widget<MaterialApp>(find.byType(MaterialApp));
      expect(app.theme?.colorScheme, AppTheme.lightScheme);
      expect(app.darkTheme?.colorScheme, AppTheme.darkScheme);
      expect(app.themeMode, ThemeMode.system);
      expect(app.themeAnimationDuration, AppDurations.base);
    });

    testWidgets('supports en and hi, and follows the device language', (
      tester,
    ) async {
      await tester.pumpWidget(App(config: devConfig()));

      final app = tester.widget<MaterialApp>(find.byType(MaterialApp));
      expect(
        app.localizationsDelegates,
        AppLocalizations.localizationsDelegates,
      );
      expect(app.supportedLocales, const [Locale('en'), Locale('hi')]);
      expect(app.locale, isNull);
    });

    for (final (device, expected, tabHome) in [
      (const Locale('hi', 'IN'), const Locale('hi'), 'होम'),
      (const Locale('en', 'IN'), const Locale('en'), 'Home'),
      (const Locale('fr', 'FR'), const Locale('en'), 'Home'),
    ]) {
      testWidgets('resolves $expected when the device language is $device', (
        tester,
      ) async {
        tester.platformDispatcher.localesTestValue = [device];
        addTearDown(tester.platformDispatcher.clearLocalesTestValue);

        await tester.pumpWidget(App(config: devConfig()));

        final context = tester.element(find.byType(Scaffold));
        expect(Localizations.localeOf(context), expected);
        expect(context.l10n.tabHome, tabHome);
      });
    }
  });
}
