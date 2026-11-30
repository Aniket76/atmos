import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:weather_app/app/app.dart';
import 'package:weather_app/core/config/app_config.dart';
import 'package:weather_app/core/config/flavor.dart';

void main() {
  group('App', () {
    testWidgets('renders a MaterialApp without the debug banner', (
      tester,
    ) async {
      final config = AppConfig.create(
        flavor: Flavor.dev,
        openWeatherApiKey: 'test-key',
        openWeatherBaseUrl: 'https://api.example.com',
      );

      await tester.pumpWidget(App(config: config));

      final app = tester.widget<MaterialApp>(find.byType(MaterialApp));
      expect(app.debugShowCheckedModeBanner, isFalse);
    });
  });
}
